# catalogue.assert_releasable(catalogue.releases,uuid)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Validate authorization, approval inputs and dependencies before selecting a candidate for public use.

**routine** · internal · `011_publication`

`(r catalogue.releases, who uuid) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:catalogue.check_machine(catalogue.adoptions,uuid,text)`](routine-catalogue-check-machine-cee818641b.md), [`routine:catalogue.input_access(uuid,uuid,boolean,uuid,boolean)`](routine-catalogue-input-access-77fa60682c.md), [`routine:catalogue.intake_ready(uuid,uuid)`](routine-catalogue-intake-ready-b0f2a29599.md), [`routine:catalogue.release_origins(uuid)`](routine-catalogue-release-origins-78af6e0918.md)
- Mentions (inferred) · [`table:catalogue.adoptions`](table-catalogue-adoptions.md)
- Reads (inferred) · [`table:access.source_admissions`](table-access-source-admissions.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:catalogue.adoption_members`](table-catalogue-adoption-members.md), [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.release_dependencies`](table-catalogue-release-dependencies.md), [`table:catalogue.release_entries`](table-catalogue-release-entries.md), [`table:catalogue.release_inputs`](table-catalogue-release-inputs.md), [`table:catalogue.reports`](table-catalogue-reports.md), [`table:catalogue.resolution_decisions`](table-catalogue-resolution-decisions.md), [`table:catalogue.support`](table-catalogue-support.md), [`table:catalogue.taxonomy_adoptions`](table-catalogue-taxonomy-adoptions.md), [`table:catalogue.verifications`](table-catalogue-verifications.md), [`table:sources.registry`](table-sources-registry.md), [`table:taxonomy.assignments`](table-taxonomy-assignments.md)
- Target of calls (inferred) · [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md)
