-- Reasoned retention is an explicit new editorial choice for a value
-- whose cited item no longer supplies it. Historical evidence stays intact.
CREATE FUNCTION catalogue.corrected(cid uuid,who uuid,base uuid,doc jsonb,choices jsonb,
    pins uuid[],note text) RETURNS uuid LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE rev uuid; earlier uuid; affected jsonb; chosen jsonb;
BEGIN
    PERFORM access.check_input(access.has_text(note) AND jsonb_typeof(choices)='object','reason_required');
    SELECT revision_id INTO earlier FROM cards.entity_revisions
        WHERE revision_id=base AND domain='catalogue' AND resource_id=cid;
    rev:=cards.save('catalogue',cid,who,'service',earlier,doc,note);
    PERFORM access.check_input(cards.eligible(rev),'incomplete_listing');
    WITH RECURSIVE origins(field,decision_id,mode,basis) AS (
        SELECT d.field,d.decision_id,d.mode,d.basis FROM cards.value_decisions d
        JOIN cards.fields(doc) f ON f.path=d.field AND f.value=d.value
        WHERE d.revision_id=base AND NOT choices?d.field
        UNION ALL
        SELECT x.field,d.decision_id,d.mode,d.basis FROM origins x
        JOIN cards.value_decisions d ON d.decision_id=x.basis WHERE x.mode='carried'
    )
    SELECT jsonb_object_agg(o.field,jsonb_build_object('mode','authored','reason',note)) INTO affected
        FROM origins o JOIN cards.value_evidence e USING(decision_id) WHERE e.relationship='supports'
        AND e.item_version IS NOT NULL AND NOT e.item_version=ANY(pins);
    chosen:=coalesce(affected,'{}')||choices;
    -- When a simple card becomes independent, keep references for unchanged fields.
    IF base IS NOT NULL AND earlier IS NULL THEN
        SELECT coalesce(jsonb_object_agg(f.path,jsonb_build_object('mode','source','from',v.item_version,
            'reason',note)),'{}')||chosen INTO chosen
        FROM preparation.item_versions v JOIN cards.value_decisions d USING(revision_id)
        JOIN cards.fields(doc) f ON f.path=d.field AND f.value=d.value
        WHERE v.revision_id=base AND v.item_version=ANY(pins) AND NOT chosen?f.path;
    END IF;
    PERFORM cards.decide(rev,earlier,who,note,chosen,pins);
    -- Capture fields deliberately left out of a reconciliation, including
    -- fields that the new autonomous identity did not previously have.
    INSERT INTO cards.value_decisions(revision_id,field,binding_id,present,mode,actor_id,reason)
        SELECT DISTINCT rev,d.field,d.binding_id,false,'omitted',who,note
        FROM preparation.item_versions v JOIN cards.value_decisions d USING(revision_id)
        WHERE v.item_version=ANY(pins) AND d.present
            AND NOT EXISTS(SELECT FROM cards.value_decisions t WHERE t.revision_id=rev AND t.field=d.field)
        ON CONFLICT DO NOTHING;
    RETURN rev;
END $$;

-- Collapse the supporters of each current listing into one vertex.
-- Only pending comparisons can connect two vertices. An unrelated pair
-- in the same adoption is not a reason to merge disconnected groups.
CREATE FUNCTION catalogue.connected(aid uuid,items uuid[],identities uuid[]) RETURNS boolean
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH RECURSIVE vertices AS (
        SELECT p.item_id,coalesce(p.listing_id,p.item_id) AS node
        FROM catalogue.proposed(aid) p WHERE p.item_id=ANY(items)
    ), edges AS (
        SELECT a.node AS x,coalesce(b.node,h.listing_id) AS y
        FROM catalogue.match_candidates h JOIN vertices a ON a.item_id=h.left_item
        LEFT JOIN vertices b ON b.item_id=h.right_item
        WHERE h.adoption_id=aid AND h.decision_id IS NULL AND
            ((h.kind='duplicate' AND b.node IS NOT NULL) OR (h.kind='identity' AND h.listing_id=ANY(identities)))
    ), reachable(node) AS (
        SELECT node FROM vertices WHERE item_id=items[array_lower(items,1)]
        UNION
        SELECT CASE WHEN e.x=r.node THEN e.y ELSE e.x END
            FROM reachable r JOIN edges e ON e.x=r.node OR e.y=r.node
    )
    SELECT EXISTS(SELECT FROM edges) AND NOT EXISTS(SELECT node FROM vertices EXCEPT SELECT node FROM reachable)
$$;

CREATE FUNCTION api.adoption_resolve(p_catalogue uuid,p_adoption uuid,p_token uuid,p_action text,
    p_items uuid[],p_document jsonb,p_choices jsonb,p_reason text,p_target uuid DEFAULT NULL,
    p_other_heads uuid[] DEFAULT '{}')
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'moderate'); a catalogue.adoptions;
    pins uuid[]; groups uuid[]; independent uuid[]; lid uuid; base uuid; saved uuid; pid uuid;
    verdict uuid; n int; changed int; additional uuid[];
BEGIN
    a:=catalogue.pending(p_catalogue,p_adoption,p_token,who);
    PERFORM access.check_input(p_action IN ('distinct','same','revise','retain','withdraw')
        AND access.has_text(p_reason) AND cardinality(p_items) BETWEEN 1 AND 500
        AND array_position(p_items,NULL) IS NULL,'invalid_decision');
    PERFORM access.check_input(cardinality(p_other_heads)=0 OR
        (p_action='same' AND p_target IS NOT NULL AND array_ndims(p_other_heads)=1
        AND cardinality(p_other_heads) BETWEEN 1 AND 499),'invalid_other_heads');
    SELECT count(*),coalesce(array_agg(item_version ORDER BY item_id) FILTER(WHERE active),'{}'),
        coalesce(array_agg(DISTINCT listing_id) FILTER(WHERE listing_id IS NOT NULL),'{}'),
        coalesce(array_agg(DISTINCT listing_id) FILTER(WHERE autonomous),'{}')
        INTO n,pins,groups,independent FROM catalogue.proposed(p_adoption) WHERE item_id=ANY(p_items);
    PERFORM access.check_version(n=cardinality(p_items));
    FOR pid IN SELECT DISTINCT preparation_id FROM preparation.items WHERE item_id=ANY(p_items) LOOP
        PERFORM catalogue.input_access(pid,who,false,CASE WHEN a.detached THEN p_catalogue END,
            lock_reader => true);
    END LOOP;
    IF p_action='distinct' THEN
        PERFORM access.check_input(p_document IS NULL AND p_choices='{}' AND cardinality(pins)=n
            AND ((n=2 AND p_target IS NULL) OR (n=1 AND p_target IS NOT NULL)),'distinct_pair_required');
    ELSE
        -- A retained identity can have no current supporters. The exact
        -- editorial head belongs to the review case, never to p_items.
        IF p_action='same' AND p_target IS NOT NULL AND NOT p_target=ANY(groups)
           AND EXISTS(SELECT FROM catalogue.match_candidates h JOIN catalogue.listings l USING(listing_id)
               WHERE h.adoption_id=p_adoption AND h.kind='identity' AND h.decision_id IS NULL
                   AND h.listing_id=p_target AND h.target_version=l.head AND h.left_item=ANY(p_items)) THEN
            groups:=array_append(groups,p_target);
            independent:=array_append(independent,p_target);
        END IF;
        -- No item can identify a second listing after its last support
        -- disappears. Only the exact pending heads selected by the
        -- moderator participate. Similarity alone never absorbs a listing.
        IF cardinality(p_other_heads)>0 THEN
            SELECT array_agg(DISTINCT h.listing_id) INTO additional
            FROM catalogue.match_candidates h JOIN catalogue.listings l USING(listing_id)
            WHERE h.adoption_id=p_adoption AND h.kind='identity' AND h.decision_id IS NULL
                AND h.left_item=ANY(p_items) AND h.target_version=ANY(p_other_heads)
                AND l.catalogue_id=p_catalogue AND l.head=h.target_version AND l.state='current'
                AND l.listing_id<>p_target AND NOT EXISTS(
                    SELECT FROM catalogue.offer_assignments WHERE listing_id=l.listing_id);
            PERFORM access.check_version(cardinality(additional)=cardinality(p_other_heads));
            groups:=groups||additional;
            independent:=independent||additional;
        END IF;
        PERFORM access.check_input(NOT EXISTS(SELECT FROM catalogue.offer_assignments
            WHERE catalogue_id=p_catalogue AND listing_id=ANY(groups) AND NOT item_id=ANY(p_items))
            AND NOT EXISTS(SELECT FROM catalogue.match_candidates h JOIN catalogue.resolution_decisions d
                USING(decision_id) WHERE h.adoption_id=p_adoption AND h.kind='identity'
                AND d.action='same' AND h.listing_id=ANY(groups))
            AND NOT EXISTS(SELECT FROM catalogue.resolution_decisions d JOIN catalogue.resolution_members m
                USING(decision_id) WHERE d.adoption_id=p_adoption AND d.action<>'distinct'
                AND (m.item_id=ANY(p_items) OR d.listing_id=ANY(groups))),'include_complete_group_once');
        IF p_action='same' THEN
            -- A third offer cannot silently overturn a prior distinction
            -- between the same two immutable inputs in this catalogue.
            PERFORM access.check_input(cardinality(pins)>=1 AND NOT EXISTS(
                SELECT FROM catalogue.match_candidates h JOIN catalogue.resolution_decisions d USING(decision_id)
                    JOIN catalogue.adoptions old ON old.adoption_id=h.adoption_id
                WHERE old.catalogue_id=p_catalogue AND d.action='distinct'
                    AND (old.adoption_id=p_adoption OR old.status IN ('applied','superseded'))
                    AND h.left_version=ANY(pins) AND (h.right_version=ANY(pins) OR
                        (h.kind='identity' AND h.listing_id=ANY(groups) AND h.target_version=(
                            SELECT head FROM catalogue.listings WHERE listing_id=h.listing_id)))),
                'duplicate_group_required');
            PERFORM access.check_input(catalogue.connected(p_adoption,p_items,independent),'unrelated_support');
        ELSE
            PERFORM access.check_input(cardinality(groups)=1 AND NOT EXISTS(
                SELECT FROM catalogue.proposed(p_adoption) WHERE item_id=ANY(p_items) AND listing_id IS NULL)
                AND EXISTS(SELECT FROM catalogue.match_candidates WHERE adoption_id=p_adoption
                    AND kind NOT IN ('duplicate','identity') AND decision_id IS NULL AND left_item=ANY(p_items)),
                'one_changed_group_required');
        END IF;
        IF p_action='withdraw' THEN
            PERFORM access.check_input(p_document IS NULL AND p_choices='{}' AND p_target IS NULL,'no_replacement');
            lid:=groups[1];
        ELSE
            IF cardinality(independent)>0 THEN
                lid:=coalesce(p_target,CASE WHEN cardinality(independent)=1 THEN independent[1] END);
                PERFORM access.check_input(lid=ANY(independent),'select_surviving_identity');
            ELSE
                PERFORM access.check_input(p_target IS NULL,'new_identity_required');
                lid:=gen_random_uuid();
            END IF;
            SELECT v.revision_id INTO base FROM catalogue.listings l JOIN catalogue.listing_versions v
                ON v.listing_version=l.head WHERE l.listing_id=coalesce(independent[1],groups[1])
                AND (cardinality(independent)<2 OR l.listing_id=lid);
            IF cardinality(independent)>1 OR (cardinality(groups)>1 AND cardinality(independent)=0) THEN
                SELECT v.revision_id INTO base FROM catalogue.listings l JOIN catalogue.listing_versions v
                    ON v.listing_version=l.head WHERE l.listing_id=lid;
            END IF;
            IF p_action='retain' THEN
                PERFORM access.check_input(p_document IS NULL AND p_choices='{}','retention_keeps_body');
                SELECT body INTO p_document FROM cards.entity_revisions WHERE revision_id=base;
            END IF;
            saved:=catalogue.corrected(p_catalogue,who,base,p_document,p_choices,pins,p_reason);
        END IF;
    END IF;
    INSERT INTO catalogue.resolution_decisions(adoption_id,action,listing_id,revision_id,actor_id,reason)
        VALUES(p_adoption,p_action,lid,saved,who,p_reason) RETURNING decision_id INTO verdict;
    INSERT INTO catalogue.resolution_members
        SELECT verdict,p.item_id,p.item_version,p.active,p.listing_id
        FROM catalogue.proposed(p_adoption) p WHERE p.item_id=ANY(p_items);
    UPDATE catalogue.match_candidates SET decision_id=verdict WHERE adoption_id=p_adoption
        AND decision_id IS NULL AND left_item=ANY(p_items)
        AND ((kind='duplicate' AND right_item=ANY(p_items) AND p_action IN ('same','distinct'))
            OR (kind='identity' AND ((p_action='distinct' AND listing_id=p_target)
                OR (p_action='same' AND listing_id=ANY(independent))))
            OR (kind NOT IN ('duplicate','identity') AND p_action<>'distinct'));
    GET DIAGNOSTICS changed=ROW_COUNT;
    PERFORM access.check_version(changed>0);
    UPDATE catalogue.adoptions SET token=gen_random_uuid() WHERE adoption_id=p_adoption RETURNING * INTO a;
    PERFORM catalogue.log(p_catalogue,who,'resolve',p_reason,jsonb_build_object('decision_id',verdict),false);
    RETURN catalogue.stage_result(a)||jsonb_build_object('decision_id',verdict,'listing_id',lid,'revision_id',saved);
END $$;
