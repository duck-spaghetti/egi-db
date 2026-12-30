# catalogue.pin_work(catalogue.releases)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Freeze the selected working entries, inputs, aliases and exact dependent versions into a release.

**routine** · internal · `011_publication`

`(r catalogue.releases) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:catalogue.adoption_members`](table-catalogue-adoption-members.md), [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.identity_aliases`](table-catalogue-identity-aliases.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.release_dependencies`](table-catalogue-release-dependencies.md), [`table:catalogue.release_entries`](table-catalogue-release-entries.md), [`table:catalogue.release_inputs`](table-catalogue-release-inputs.md), [`table:catalogue.territories`](table-catalogue-territories.md), [`table:catalogue.verifications`](table-catalogue-verifications.md), [`table:geo.observations`](table-geo-observations.md), [`table:geo.position_jobs`](table-geo-position-jobs.md), [`table:geo.reviews`](table-geo-reviews.md), [`table:geo.service_coverage`](table-geo-service-coverage.md), [`table:i18n.revision_content_links`](table-i18n-revision-content-links.md), [`table:i18n.translation_heads`](table-i18n-translation-heads.md), [`view:catalogue.shared_entities`](view-catalogue-shared-entities.md)
- Target of calls (inferred) · [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md)
- Writes (inferred) · [`table:catalogue.release_aliases`](table-catalogue-release-aliases.md), [`table:catalogue.release_coverage`](table-catalogue-release-coverage.md), [`table:catalogue.release_dependencies`](table-catalogue-release-dependencies.md), [`table:catalogue.release_entries`](table-catalogue-release-entries.md), [`table:catalogue.release_inputs`](table-catalogue-release-inputs.md), [`table:catalogue.release_positions`](table-catalogue-release-positions.md), [`table:catalogue.release_translations`](table-catalogue-release-translations.md)
