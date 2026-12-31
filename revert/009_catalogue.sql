-- Revert egi_catalogue:009_catalogue
-- requires: 007_preparation
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();

DROP VIEW catalogue.shared_entities;
ALTER TABLE preparation.preparations DROP CONSTRAINT protected_intake;
ALTER TABLE access.automation_policies DROP CONSTRAINT automation_catalogue;
ALTER TABLE access.visibility_policies DROP CONSTRAINT visibility_catalogue;
ALTER TABLE access.contact_protections DROP CONSTRAINT protection_catalogue;
ALTER TABLE i18n.translations DROP CONSTRAINT translation_catalogue;
ALTER TABLE i18n.translation_update_requests DROP CONSTRAINT requested_catalogue;
DROP FUNCTION
    api.catalogue_history,
    api.catalogue_overview,
    api.revise_listing,
    api.adoption_apply,
    catalogue.advance_simple,
    catalogue.install_group,
    catalogue.refresh_requests,
    api.adoption_resolve,
    catalogue.corrected,
    api.adoption_preview,
    api.adoption_cancel,
    catalogue.pending,
    api.adoption_stage,
    catalogue.check_machine,
    catalogue.stage_result,
    catalogue.connected,
    catalogue.compare,
    catalogue.pairable,
    catalogue.proposed,
    catalogue.review_inputs,
    catalogue.input_access,
    catalogue.automated,
    api.automation_grant,
    api.catalogue_settings,
    api.catalogue_create,
    catalogue.coverage,
    catalogue.log,
    catalogue.authorize;
DROP TABLE
    catalogue.events,
    catalogue.exclusions,
    catalogue.match_candidates,
    catalogue.resolution_members,
    catalogue.resolution_decisions,
    catalogue.identity_aliases,
    catalogue.offer_assignments,
    catalogue.support,
    catalogue.listing_versions,
    catalogue.listings,
    catalogue.adoption_members,
    catalogue.adoptions,
    catalogue.taxonomy_adoptions,
    catalogue.language_priorities,
    catalogue.territories,
    catalogue.configurations,
    catalogue.catalogues;
DROP SCHEMA catalogue;

COMMIT;
