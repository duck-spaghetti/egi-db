CREATE FUNCTION catalogue.refresh_requests(cid uuid) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    DELETE FROM i18n.translation_update_requests WHERE catalogue_id=cid;
    INSERT INTO i18n.translation_update_requests(catalogue_id,content_id)
        SELECT cid,u.content_id FROM catalogue.shared_entities x
        JOIN i18n.revision_content_links u USING(revision_id) WHERE x.catalogue_id=cid
        UNION
        SELECT cid,t.label_content_id FROM catalogue.catalogues c
        JOIN catalogue.taxonomy_adoptions a USING(configuration_id)
        JOIN taxonomy.term_revisions t USING(axis_id,release_id)
        WHERE c.catalogue_id=cid AND t.label_content_id IS NOT NULL;
END $$;

CREATE FUNCTION catalogue.install_group(cid uuid,who uuid,lid uuid,rev uuid,pins uuid[],former uuid[],note text)
RETURNS uuid LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
DECLARE version uuid:=gen_random_uuid(); old uuid;
BEGIN
    SELECT head INTO old FROM catalogue.listings WHERE catalogue_id=cid AND listing_id=lid AND state='current';
    IF rev IS NULL THEN
        PERFORM access.check_version(old IS NOT NULL);
        INSERT INTO catalogue.exclusions(catalogue_id,item_id,listing_id,actor_id,reason)
            SELECT cid,item_id,lid,who,note FROM catalogue.offer_assignments WHERE listing_id=lid;
        DELETE FROM catalogue.offer_assignments WHERE listing_id=lid;
        UPDATE catalogue.listings SET state='withdrawn' WHERE listing_id=lid;
        RETURN old;
    END IF;
    IF old IS NULL THEN
        INSERT INTO catalogue.listings(listing_id,catalogue_id,head) VALUES(lid,cid,version);
    ELSE
        UPDATE catalogue.listings SET head=version WHERE listing_id=lid;
    END IF;
    INSERT INTO catalogue.listing_versions(listing_version,listing_id,prior,revision_id,actor_id,reason)
        VALUES(version,lid,old,rev,who,note);
    INSERT INTO catalogue.support SELECT version,preparation_id,item_id,item_version
        FROM preparation.item_versions WHERE item_version=ANY(pins);
    DELETE FROM catalogue.offer_assignments WHERE catalogue_id=cid AND listing_id=ANY(former);
    INSERT INTO catalogue.offer_assignments SELECT cid,item_id,lid FROM catalogue.support WHERE listing_version=version;
    UPDATE catalogue.listings SET state='superseded'
        WHERE catalogue_id=cid AND listing_id=ANY(former) AND listing_id<>lid;
    INSERT INTO catalogue.identity_aliases(catalogue_id,old_id,listing_id,actor_id,reason)
        SELECT cid,x,lid,who,note FROM unnest(former) x WHERE x<>lid;
    RETURN version;
END $$;

-- Keep the common case set-based. One item always has one current assignment,
-- even when an autonomous listing has several sources.
CREATE FUNCTION catalogue.advance_simple(a catalogue.adoptions,who uuid,note text)
RETURNS void LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    WITH work AS MATERIALIZED (
        SELECT m.item_id,m.item_version,v.revision_id,gen_random_uuid() AS version,
            coalesce(l.listing_id,gen_random_uuid()) AS lid,l.head AS previous
        FROM catalogue.adoption_members m JOIN preparation.item_versions v USING(item_version)
        JOIN cards.service_revisions r ON r.revision_id=v.revision_id
        LEFT JOIN catalogue.offer_assignments o ON o.catalogue_id=a.catalogue_id AND o.item_id=m.item_id
        LEFT JOIN catalogue.listings l ON l.listing_id=o.listing_id
        LEFT JOIN catalogue.support s ON s.listing_version=l.head AND s.item_id=m.item_id
        WHERE m.adoption_id=a.adoption_id AND (l.listing_id IS NULL OR
            (l.anchor IS NOT NULL AND m.item_version<>s.item_version))
            AND NOT EXISTS(SELECT FROM catalogue.exclusions e WHERE e.catalogue_id=a.catalogue_id
                AND e.item_id=m.item_id)
    ), opened AS (
        INSERT INTO catalogue.listings(listing_id,catalogue_id,anchor,head)
            SELECT lid,a.catalogue_id,item_id,version FROM work WHERE previous IS NULL RETURNING listing_id
    ), moved AS (
        UPDATE catalogue.listings l SET head=w.version FROM work w
            WHERE l.listing_id=w.lid AND w.previous IS NOT NULL RETURNING l.listing_id
    ), pinned AS (
        INSERT INTO catalogue.listing_versions(listing_version,listing_id,prior,revision_id,actor_id,reason)
            SELECT version,lid,previous,revision_id,who,note FROM work RETURNING listing_version
    ), linked AS (
        INSERT INTO catalogue.support SELECT version,a.preparation_id,item_id,item_version FROM work
    )
    INSERT INTO catalogue.offer_assignments SELECT a.catalogue_id,item_id,lid FROM work WHERE previous IS NULL;
END $$;

CREATE FUNCTION api.adoption_apply(p_catalogue uuid,p_adoption uuid,p_token uuid,p_reason text)
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,pg_temp AS $$
DECLARE who uuid:=catalogue.authorize(p_catalogue,'adopt'); a catalogue.adoptions; decision record;
BEGIN
    a:=catalogue.pending(p_catalogue,p_adoption,p_token,who);
    PERFORM access.check_input(access.has_text(p_reason),'reason_required');
    IF NOT access.member('egi_app_editor') THEN
        PERFORM catalogue.check_machine(a,who,'adopt');
        PERFORM access.authorize(a.actor_id=who AND NOT EXISTS(SELECT FROM catalogue.resolution_decisions
            WHERE adoption_id=p_adoption));
    ELSIF EXISTS(SELECT FROM catalogue.match_candidates WHERE adoption_id=p_adoption)
        OR EXISTS(SELECT FROM catalogue.catalogues WHERE catalogue_id=p_catalogue AND intake_id=a.preparation_id)
    THEN
        PERFORM access.need('catalogue',p_catalogue,'moderate');
        PERFORM catalogue.review_inputs(a,who,true);
    END IF;
    PERFORM access.check_version(NOT EXISTS(SELECT FROM catalogue.match_candidates
        WHERE adoption_id=p_adoption AND decision_id IS NULL));
    FOR decision IN
        SELECT d.*,coalesce(array_agg(m.item_version) FILTER(WHERE m.active),'{}') AS pins,
            ARRAY(SELECT r.previous_listing FROM catalogue.resolution_members r
                    WHERE r.decision_id=d.decision_id AND r.previous_listing IS NOT NULL
                UNION
                SELECT h.listing_id FROM catalogue.match_candidates h
                    WHERE h.adoption_id=p_adoption AND h.decision_id=d.decision_id AND h.kind='identity') AS former
        FROM catalogue.resolution_decisions d JOIN catalogue.resolution_members m USING(decision_id)
        WHERE d.adoption_id=p_adoption AND d.action<>'distinct' GROUP BY d.decision_id
    LOOP
        PERFORM catalogue.install_group(p_catalogue,decision.actor_id,decision.listing_id,decision.revision_id,
            decision.pins,decision.former,decision.reason);
    END LOOP;
    PERFORM catalogue.advance_simple(a,who,p_reason);
    UPDATE catalogue.adoptions SET status='superseded' WHERE adoption_id=a.prior;
    UPDATE catalogue.adoptions SET status='applied',applied_at=clock_timestamp() WHERE adoption_id=p_adoption;
    PERFORM catalogue.refresh_requests(p_catalogue);
    RETURN catalogue.log(p_catalogue,who,'apply',p_reason,jsonb_build_object('adoption_id',p_adoption));
END $$;
