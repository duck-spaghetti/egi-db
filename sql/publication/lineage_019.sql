-- Trace the frozen graph once. Freeze and review check admission only.
-- Activation and restoration also require the current moderation decision.
CREATE OR REPLACE FUNCTION catalogue.trace_release(rid uuid,check_reports boolean)
RETURNS TABLE(source_id uuid,acquisition_id uuid)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH RECURSIVE selected AS (
        SELECT revision_id FROM catalogue.release_dependencies WHERE release_id=rid
        UNION
        SELECT revision_id FROM catalogue.release_entries WHERE release_id=rid
    ), converted AS (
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
            WHERE d.mode IN ('authored','observed') AND d.basis IS NULL AND b.present AND b.value=d.value
    ), decisions AS (
        SELECT d.decision_id,d.revision_id,d.basis,NULL::uuid AS consumer FROM cards.value_decisions d
            JOIN selected USING(revision_id) WHERE d.present
        UNION
        SELECT p.decision_id,p.revision_id,p.basis,d.revision_id FROM decisions d
            LEFT JOIN repeated x ON x.decision_id=d.decision_id
            JOIN cards.value_decisions p ON p.decision_id=coalesce(d.basis,x.basis)
    ), draft_edges AS (
        SELECT v.item_version,v.prior AS parent FROM preparation.item_versions v
            JOIN preparation.item_versions p ON p.item_version=v.prior WHERE p.draft IS NOT NULL
        UNION ALL
        SELECT h.item_version,h.origin FROM preparation.recovery_origins h
            JOIN preparation.item_versions p ON p.item_version=h.origin WHERE p.draft IS NOT NULL
    ), versions AS (
        SELECT v.item_version,v.prior,v.origin FROM preparation.item_versions v JOIN (
            SELECT revision_id FROM selected UNION SELECT revision_id FROM decisions
        ) relevant USING(revision_id)
        UNION
        -- A draft has no field decisions. Preserve the chain across
        -- completion of partial imports and selections of draft proposals.
        SELECT p.item_version,p.prior,p.origin FROM versions v JOIN draft_edges h USING(item_version)
            JOIN preparation.item_versions p ON p.item_version=h.parent
    ), applied AS MATERIALIZED (
        -- Rejected, skipped, missing and unchanged entries can also hold
        -- this pin. Extract the (potentially large) plan once per token.
        SELECT DISTINCT s.token,s.source_id FROM versions v
            LEFT JOIN preparation.sync_entries e ON e.item_version=v.item_version AND e.status='applied'
            LEFT JOIN preparation.sync_versions s USING(sync_version)
            WHERE v.origin='sync'
    ), observations AS (
        SELECT l.acquisition_id,NULL::uuid AS expected FROM decisions d
            JOIN cards.value_evidence e USING(decision_id)
            JOIN preparation.assertions f USING(assertion_id) JOIN preparation.locators l USING(locator_id)
            WHERE e.relationship='supports'
        UNION
        SELECT (p.body->>'acquisition_id')::uuid,s.source_id FROM applied s
            LEFT JOIN preparation.sync_plans p USING(token)
        UNION
        SELECT coalesce(x.acquisition_id,l.acquisition_id),NULL FROM versions v
            LEFT JOIN preparation.proposals p ON p.selected_version=v.item_version
            LEFT JOIN preparation.interpretations i USING(interpretation_id)
            LEFT JOIN preparation.normalized_subjects n USING(subject_id)
            LEFT JOIN preparation.acquisition_records x USING(record_version)
            LEFT JOIN ai.jobs j ON j.job_id=p.job_id
            LEFT JOIN preparation.assertions f ON f.assertion_id=j.assertion_id
            LEFT JOIN preparation.locators l ON l.locator_id=f.locator_id
            WHERE v.origin='proposal'
    )
    SELECT DISTINCT a.source_id,o.acquisition_id FROM observations o
        LEFT JOIN sources.acquisitions a ON a.acquisition_id=o.acquisition_id
            AND (o.expected IS NULL OR a.source_id=o.expected)
    UNION ALL
    -- A missing approval is a denial sentinel, like a missing applied
    -- observation. Only the exact pin entering the catalogue needs review.
    -- Ancestors inside that same preparation remain evidence, not new pins.
    SELECT NULL::uuid,NULL::uuid WHERE check_reports AND EXISTS(
        SELECT FROM catalogue.prepared_reports w JOIN preparation.item_versions v USING(item_id)
            JOIN decisions d USING(revision_id)
            LEFT JOIN cards.entity_revisions r ON r.revision_id=d.consumer
            WHERE (d.consumer IS NULL OR r.domain='catalogue')
                AND (w.accepted_version IS DISTINCT FROM v.item_version
                    OR w.catalogue_id<>(SELECT catalogue_id FROM catalogue.releases WHERE release_id=rid)))
$$;
COMMENT ON FUNCTION catalogue.trace_release IS 'Trace frozen observations and optionally recheck the exact selected report pins at activation.';
