-- Revert egi_catalogue:012_readers
-- requires: 011_publication
BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;
SET LOCAL ROLE egi_core_owner;
SELECT access.guard_revert();

DROP INDEX catalogue.support_item;
DROP FUNCTION
    api.activity,
    api.contributions,
    api.catalogue_lineage,
    api.catalogue_field_evidence,
    api.hsds_rows,
    hsds.project,
    hsds.graph,
    hsds.related_id,
    api.catalogue_opening,
    api.catalogue_export,
    api.catalogue_supplements,
    api.catalogue_facets,
    api.catalogue_header,
    api.catalogue_detail,
    api.catalogue_rows,
    catalogue.present,
    catalogue.places,
    catalogue.organizations,
    catalogue.attribution,
    catalogue.pick,
    catalogue.matching,
    catalogue.same_site,
    catalogue.filters,
    catalogue.area_allowed,
    catalogue.taxonomy,
    catalogue.details,
    catalogue.weekly,
    catalogue.contacts,
    catalogue.addresses,
    catalogue.position,
    catalogue.subject,
    catalogue.label,
    catalogue.wording,
    catalogue.trial_allowed,
    api.catalogue_check,
    catalogue.assert_snapshot,
    api.catalogue_snapshot,
    api.catalogues;
DROP SCHEMA hsds;

COMMIT;
