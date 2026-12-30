-- Revert egi_catalogue:005_references
-- requires: 004_sources
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();

DROP TRIGGER complete_build ON geo.address_builds;
ALTER TABLE access.automation_policies DROP CONSTRAINT automated_area;
ALTER TABLE geo.streets DROP COLUMN search_name, DROP COLUMN search_body;
ALTER TABLE geo.civic_numbers DROP COLUMN match_key, DROP COLUMN civic_number;
DROP FUNCTION
    api.translation_worklist,
    i18n.resolve,
    api.translation_publish,
    api.translation_review,
    api.translation_propose,
    i18n.require_target,
    i18n.unit,
    api.languages,
    api.register_language,
    api.vocabulary_mapping,
    api.vocabulary_terms,
    api.vocabulary_axes,
    api.vocabulary_release,
    api.address_suggest,
    api.address_lookup,
    api.address_status,
    api.address_activate,
    api.address_load_civics,
    api.address_load_streets,
    api.address_begin,
    geo.complete_build,
    geo.suggest,
    geo.search_results,
    geo.street_candidates,
    geo.map_address,
    geo.address,
    geo.address_source,
    geo.pin,
    geo.activate,
    geo.status,
    geo.load_accesses,
    geo.load_streets,
    geo.require_staging,
    geo.begin_build,
    geo.check_receipt,
    geo.build_key,
    geo.split_civic,
    geo.civic_label,
    geo.civic_key,
    geo.search_key,
    api.territories,
    api.territory_save;
DROP TABLE
    i18n.translation_heads,
    i18n.translation_publications,
    i18n.translation_reviews,
    i18n.translations,
    i18n.translation_update_requests,
    i18n.content_units,
    i18n.languages,
    taxonomy.source_mappings,
    taxonomy.broader_links,
    taxonomy.term_revisions,
    taxonomy.release_axes,
    taxonomy.releases,
    taxonomy.terms,
    taxonomy.axes,
    taxonomy.vocabularies,
    geo.active_address_builds,
    geo.civic_numbers,
    geo.streets,
    geo.address_builds,
    geo.territory_revisions,
    geo.territories;
DROP SCHEMA i18n;
DROP SCHEMA taxonomy;
DROP SCHEMA geo;

COMMIT;
