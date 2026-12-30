CREATE OR REPLACE FUNCTION catalogue.check_visitor_release() RETURNS trigger
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    IF NOT EXISTS(SELECT FROM sources.visitor_uploads WHERE state='admitted') THEN RETURN NEW; END IF;
    PERFORM access.authorize(NOT EXISTS(
        WITH RECURSIVE selected AS (
            SELECT revision_id FROM catalogue.release_dependencies WHERE release_id=NEW.release_id
            UNION
            SELECT v.revision_id FROM catalogue.release_entries e JOIN catalogue.support s USING(listing_version)
                JOIN preparation.item_versions v USING(item_version) WHERE e.release_id=NEW.release_id
        ), decisions AS (
            SELECT d.decision_id,d.revision_id,d.basis FROM cards.value_decisions d
                JOIN selected USING(revision_id) WHERE d.present
            UNION
            SELECT p.decision_id,p.revision_id,p.basis FROM decisions d
                JOIN cards.value_decisions p ON p.decision_id=d.basis
        ), observations AS (
            SELECT l.acquisition_id FROM decisions d JOIN cards.value_evidence e USING(decision_id)
                JOIN preparation.assertions f USING(assertion_id) JOIN preparation.locators l USING(locator_id)
                WHERE e.relationship='supports'
            UNION
            SELECT x.acquisition_id FROM preparation.item_versions v JOIN (
                SELECT revision_id FROM selected UNION SELECT revision_id FROM decisions
            ) relevant USING(revision_id)
                JOIN preparation.proposals p ON p.selected_version=v.item_version
                JOIN preparation.interpretations i USING(interpretation_id)
                JOIN preparation.normalized_subjects n USING(subject_id)
                JOIN preparation.acquisition_records x USING(record_version)
        )
        SELECT FROM observations JOIN sources.visitor_uploads u USING(acquisition_id)
            JOIN sources.acquisitions a USING(acquisition_id)
            WHERE u.catalogue_id<>NEW.catalogue_id OR NOT a.provenance @> '{"public":true}'
                OR NOT sources.available(a.acquisition_id)));
    RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION catalogue.release_origins(rid uuid) RETURNS TABLE(source_id uuid)
LANGUAGE sql STABLE SET search_path=pg_catalog,pg_temp AS $$
    WITH RECURSIVE selected AS (
        SELECT revision_id FROM catalogue.release_dependencies WHERE release_id=rid
        UNION
        SELECT v.revision_id FROM catalogue.release_entries e JOIN catalogue.support s USING(listing_version)
            JOIN preparation.item_versions v USING(item_version) WHERE e.release_id=rid
    ), decisions AS (
        SELECT d.decision_id,d.revision_id,d.basis FROM cards.value_decisions d
            JOIN selected USING(revision_id) WHERE d.present
        UNION
        SELECT parent.decision_id,parent.revision_id,parent.basis FROM decisions d
            JOIN cards.value_decisions parent ON parent.decision_id=d.basis
    ), versions AS (
        SELECT v.item_id,v.item_version FROM preparation.item_versions v JOIN (
            SELECT revision_id FROM selected UNION SELECT revision_id FROM decisions
        ) relevant USING(revision_id)
    )
    SELECT i.source_id FROM versions v JOIN preparation.items i USING(item_id) WHERE i.source_id IS NOT NULL
    UNION
    SELECT a.source_id FROM decisions d JOIN cards.value_evidence e USING(decision_id)
        JOIN preparation.assertions f USING(assertion_id) JOIN preparation.locators l USING(locator_id)
        JOIN sources.acquisitions a USING(acquisition_id) WHERE e.relationship='supports'
    UNION
    SELECT a.source_id FROM versions v JOIN preparation.proposals p ON p.selected_version=v.item_version
        JOIN preparation.interpretations i USING(interpretation_id)
        JOIN preparation.normalized_subjects n USING(subject_id)
        JOIN preparation.acquisition_records x USING(record_version)
        JOIN sources.acquisitions a USING(acquisition_id)
$$;
