-- Revert egi_catalogue:011_publication
-- requires: 010_moderation
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();

DROP TRIGGER public_change ON catalogue.catalogues;
DROP TRIGGER preview_translation ON i18n.translation_heads;
ALTER TABLE catalogue.catalogues DROP CONSTRAINT active_selection;
DROP INDEX catalogue.alias_destinations;
DROP INDEX access.protection_origin;
DROP FUNCTION
    api.public_sequence,
    api.contact_resolve,
    api.contact_protect,
    api.visibility_set,
    catalogue.contact_visible,
    catalogue.visible,
    catalogue.identity_group,
    api.release_compare,
    api.release_history,
    api.release_activate,
    api.release_review,
    api.release_freeze,
    catalogue.assert_releasable,
    catalogue.copy_release,
    catalogue.pin_work,
    catalogue.translation_changed,
    catalogue.track_public_change;
DROP TABLE
    catalogue.public_changes,
    catalogue.activations,
    catalogue.release_approvals,
    catalogue.release_coverage,
    catalogue.release_positions,
    catalogue.release_translations,
    catalogue.release_aliases,
    catalogue.release_dependencies,
    catalogue.release_entries,
    catalogue.release_inputs,
    catalogue.releases;

COMMIT;
