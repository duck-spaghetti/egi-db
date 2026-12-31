-- Walk the frozen graph, never the current preparation heads. Support
-- membership alone does not mean that a field was selected in a merge.
CREATE FUNCTION catalogue.release_evidence(rid uuid)
RETURNS TABLE(source_id uuid,acquisition_id uuid)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH RECURSIVE selected AS (
        SELECT revision_id FROM catalogue.release_dependencies WHERE release_id=rid
        UNION
        SELECT revision_id FROM catalogue.release_entries WHERE release_id=rid
    ), repeated AS (
        -- An explicit editorial label cannot erase a retained value's
        -- history. Handle old versions that recorded no basis on re-entry.
        SELECT d.decision_id,b.decision_id AS basis FROM cards.entity_revisions r
            JOIN cards.value_decisions d USING(revision_id)
            JOIN cards.value_decisions b ON b.revision_id=r.prior AND b.field=d.field
            WHERE r.prior IS NOT NULL AND d.mode IN ('authored','observed') AND d.basis IS NULL
                AND b.present AND b.value=d.value
    ), decisions AS (
        SELECT d.decision_id,d.revision_id,d.basis FROM cards.value_decisions d
            JOIN selected USING(revision_id) WHERE d.present
        UNION
        SELECT p.decision_id,p.revision_id,p.basis FROM decisions d
            LEFT JOIN repeated x USING(decision_id)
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
$$;
COMMENT ON FUNCTION catalogue.release_evidence IS 'Exact applied observations behind selected revisions, including unresolved origins as a denial sentinel.';

CREATE OR REPLACE FUNCTION catalogue.release_origins(rid uuid) RETURNS TABLE(source_id uuid)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    SELECT DISTINCT source_id FROM catalogue.release_evidence(rid)
$$;

CREATE OR REPLACE FUNCTION catalogue.check_visitor_release() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    -- Activation and restoration both insert here, irrespective of actor.
    -- Suppression requires the exclusive fence. Read anew after fencing.
    PERFORM sources.try_registry(false);
    PERFORM access.authorize(NOT EXISTS(
        SELECT FROM catalogue.release_evidence(NEW.release_id) e
        LEFT JOIN catalogue.visitor_settings s USING(source_id)
        LEFT JOIN sources.acquisitions a USING(acquisition_id)
        LEFT JOIN sources.visitor_uploads u USING(acquisition_id)
        WHERE NOT EXISTS(SELECT FROM access.source_admissions d WHERE d.source_id=e.source_id AND d.approved)
           OR NOT sources.available(e.acquisition_id)
           OR ((s.catalogue_id IS NOT NULL OR u.upload_id IS NOT NULL) AND
              (s.catalogue_id IS DISTINCT FROM NEW.catalogue_id OR u.catalogue_id IS DISTINCT FROM NEW.catalogue_id
               OR u.state IS DISTINCT FROM 'admitted' OR (a.provenance @> '{"public":true}') IS NOT TRUE))));
    PERFORM access.authorize(NOT EXISTS(
        SELECT FROM catalogue.release_inputs i JOIN catalogue.adoption_members m USING(adoption_id)
            JOIN preparation.item_versions v USING(item_version)
            JOIN catalogue.prepared_reports w ON w.item_id=v.item_id
            WHERE i.release_id=NEW.release_id AND (w.catalogue_id<>NEW.catalogue_id
               OR w.accepted_version IS DISTINCT FROM m.item_version)));
    RETURN NEW;
END $$;
