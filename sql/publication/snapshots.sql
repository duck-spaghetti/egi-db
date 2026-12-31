CREATE FUNCTION catalogue.copy_release(r catalogue.releases) RETURNS void
LANGUAGE plpgsql SET search_path=pg_catalog,pg_temp AS $$
BEGIN
    INSERT INTO catalogue.release_inputs
        SELECT r.release_id,catalogue_id,preparation_id,adoption_id
        FROM catalogue.release_inputs WHERE release_id=r.restored_from;
    INSERT INTO catalogue.release_entries
        SELECT r.release_id,catalogue_id,listing_id,listing_version,revision_id,verification_id,sort_name
        FROM catalogue.release_entries WHERE release_id=r.restored_from;
    INSERT INTO catalogue.release_dependencies
        SELECT r.release_id,revision_id,standalone
        FROM catalogue.release_dependencies WHERE release_id=r.restored_from;
    INSERT INTO catalogue.release_aliases
        SELECT r.release_id,old_id,listing_id
        FROM catalogue.release_aliases WHERE release_id=r.restored_from;
    INSERT INTO catalogue.release_translations
        SELECT r.release_id,catalogue_id,content_id,language,publication_id
        FROM catalogue.release_translations WHERE release_id=r.restored_from;
    INSERT INTO catalogue.release_positions
        SELECT r.release_id,listing_id,binding_id,binding_version,address_id,review_id
        FROM catalogue.release_positions WHERE release_id=r.restored_from;
    INSERT INTO catalogue.release_coverage
        SELECT r.release_id,listing_id,territory_id,membership_id
        FROM catalogue.release_coverage WHERE release_id=r.restored_from;
END $$;

-- Collect the exact source identities behind the frozen selection. A
-- preparation can have no registered source of its own yet still cite
-- assertions or a selected interpretation. Follow carried decisions back
-- through the immutable version chain, never through an item's latest head.
CREATE FUNCTION catalogue.release_origins(rid uuid) RETURNS TABLE(source_id uuid)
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
