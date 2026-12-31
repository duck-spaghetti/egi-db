-- Trace the frozen graph once. Freeze and review check admission only.
-- Activation and restoration also require the current moderation decision.
CREATE OR REPLACE FUNCTION catalogue.trace_release(rid uuid,check_reports boolean)
RETURNS TABLE(source_id uuid,acquisition_id uuid)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH selected AS (
        SELECT revision_id FROM catalogue.release_dependencies WHERE release_id=rid
        UNION
        SELECT revision_id FROM catalogue.release_entries WHERE release_id=rid
    ), decisions AS MATERIALIZED (
        SELECT * FROM catalogue.field_history(ARRAY(SELECT revision_id FROM selected),false)
    ), versions AS MATERIALIZED (
        SELECT v.item_version,v.origin FROM catalogue.input_history(ARRAY(
            SELECT revision_id FROM selected UNION SELECT revision_id FROM decisions
        )) AS h(item_version) JOIN preparation.item_versions v USING(item_version)
    ), pins AS NOT MATERIALIZED (
        -- Restrict to reported items before examining their moderation.
        SELECT v.item_id,v.item_version,v.preparation_id
        FROM decisions d JOIN preparation.item_versions v USING(revision_id)
            LEFT JOIN cards.entity_revisions r ON r.revision_id=d.consumer
        WHERE d.consumer IS NULL OR r.domain='catalogue'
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
        -- A directly accepted intake item has no prepare decision. Its
        -- reserved workspace survives the removal of its last membership.
        SELECT FROM preparation.preparations t JOIN pins v USING(preparation_id)
            WHERE t.intake_for IS NOT NULL
                AND (t.intake_for<>(SELECT catalogue_id FROM catalogue.releases WHERE release_id=rid)
                    OR NOT catalogue.intake_ready(v.preparation_id,v.item_version))
        UNION ALL
        SELECT FROM catalogue.prepared_reports w JOIN pins v USING(item_id)
            WHERE (w.accepted_version IS DISTINCT FROM v.item_version
                    OR w.catalogue_id<>(SELECT catalogue_id FROM catalogue.releases WHERE release_id=rid)))
$$;
COMMENT ON FUNCTION catalogue.trace_release IS 'Trace frozen observations and optionally recheck the exact selected report pins at activation.';
