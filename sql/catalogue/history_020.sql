-- Follow stored pins first. For older writers infer only an identical
-- field of the direct predecessor. Retain the edge across domains so
-- callers can distinguish the selected item from earlier draft edits.
CREATE FUNCTION catalogue.field_history(revisions uuid[],include_omitted boolean)
RETURNS TABLE(root uuid,decision_id uuid,revision_id uuid,consumer uuid)
LANGUAGE sql STABLE SET plan_cache_mode=force_custom_plan SET search_path=pg_catalog,pg_temp AS $$
    -- The seed ranges from one detail to a complete directory. Size
    -- this join for the current array rather than a generic ten rows.
    WITH RECURSIVE converted AS (
        -- Before 019 the first independent revision had no entity prior.
        -- Its simple predecessor is frozen at supersession. An alias added
        -- by a later merge is not a predecessor of the first revision.
        SELECT v.revision_id,p.revision_id AS prior
        FROM catalogue.identity_aliases a
        JOIN catalogue.listings l ON l.listing_id=a.old_id AND l.anchor IS NOT NULL AND l.state='superseded'
        JOIN catalogue.listing_versions p ON p.listing_version=l.head
        JOIN catalogue.listing_versions v ON v.listing_id=a.listing_id AND v.prior IS NULL
        LEFT JOIN catalogue.resolution_decisions r ON r.revision_id=v.revision_id
        WHERE (r.decision_id IS NULL AND EXISTS(
            SELECT FROM catalogue.support s JOIN preparation.item_versions i USING(item_version)
            WHERE s.listing_version=v.listing_version AND s.item_id=l.anchor AND i.revision_id=p.revision_id))
        OR (EXISTS(SELECT FROM catalogue.resolution_members m
                WHERE m.decision_id=r.decision_id AND m.previous_listing=l.listing_id)
            AND NOT EXISTS(SELECT FROM catalogue.resolution_members m
                WHERE m.decision_id=r.decision_id AND m.previous_listing<>l.listing_id))
    ), predecessors AS (
        SELECT revision_id,prior FROM cards.entity_revisions WHERE prior IS NOT NULL
        UNION ALL
        SELECT revision_id,prior FROM converted
    ), repeated AS (
        SELECT d.decision_id,b.decision_id AS basis FROM predecessors r
            JOIN cards.value_decisions d USING(revision_id)
            JOIN cards.value_decisions b ON b.revision_id=r.prior AND b.field=d.field
            WHERE d.mode IN ('authored','observed','cleared') AND d.basis IS NULL AND b.present AND b.value=d.value
    ), chain(root,decision_id,revision_id,basis,consumer) AS (
        SELECT d.decision_id,d.decision_id,d.revision_id,d.basis,NULL::uuid
            FROM cards.value_decisions d JOIN unnest(revisions) AS seed(revision_id) USING(revision_id)
            WHERE d.present OR include_omitted
        UNION
        SELECT d.root,p.decision_id,p.revision_id,p.basis,d.revision_id FROM chain d
            LEFT JOIN repeated x ON x.decision_id=d.decision_id
            JOIN cards.value_decisions p ON p.decision_id=coalesce(d.basis,x.basis)
            WHERE coalesce(d.basis,x.basis) IS NOT NULL
    )
    SELECT c.root,c.decision_id,c.revision_id,c.consumer FROM chain c
$$;
COMMENT ON FUNCTION catalogue.field_history IS 'Resolve explicit and historical field bases for release checks, automation and authorized editorial reads.';

-- A draft has no field decisions. Preserve the chain across completion
-- of partial imports and selections of draft proposals.
CREATE FUNCTION catalogue.input_history(revisions uuid[]) RETURNS SETOF uuid
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH RECURSIVE draft_edges AS (
        SELECT v.item_version,v.prior AS parent FROM preparation.item_versions v
            JOIN preparation.item_versions p ON p.item_version=v.prior WHERE p.draft IS NOT NULL
        UNION ALL
        SELECT h.item_version,h.origin FROM preparation.recovery_origins h
            JOIN preparation.item_versions p ON p.item_version=h.origin WHERE p.draft IS NOT NULL
    ), versions AS (
        SELECT v.item_version FROM preparation.item_versions v
            JOIN unnest(revisions) AS seed(revision_id) USING(revision_id)
        UNION
        SELECT h.parent FROM versions v JOIN draft_edges h USING(item_version)
    )
    SELECT item_version FROM versions
$$;
COMMENT ON FUNCTION catalogue.input_history IS 'Resolve typed inputs and preceding drafts for automation and publication.';
