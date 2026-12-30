# catalogue.pick(jsonb,uuid,jsonb,integer,integer)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/readers.md) · [Index](inventory-catalogue.md)

Select and order permitted listings from the chosen release, working set or private trial.

**routine** · internal · `012_readers`

`(ctx jsonb, wanted uuid, f jsonb, maxrows integer, start_at integer) → TABLE(id uuid, pin uuid, rev uuid, check_id uuid, matches uuid[])`

plpgsql · invoker · `plan_cache_mode=force_custom_plan, search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:catalogue.filters(jsonb)`](routine-catalogue-filters-74e7b28079.md), [`routine:catalogue.label(jsonb,uuid,text)`](routine-catalogue-label-4dfc391226.md), [`routine:catalogue.matching(jsonb,uuid,uuid,uuid,jsonb)`](routine-catalogue-matching-bacb72be6f.md), [`routine:catalogue.subject(jsonb,uuid)`](routine-catalogue-subject-cd6483e4c8.md), [`routine:catalogue.trial_allowed(uuid,uuid,text,text,text)`](routine-catalogue-trial-allowed-fd3e6760b5.md), [`routine:catalogue.visible(uuid,uuid)`](routine-catalogue-visible-b68977b35b.md)
- Reads (inferred) · [`table:access.visibility_policies`](table-access-visibility-policies.md), [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.service_revisions`](table-cards-service-revisions.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.moderation_withdrawals`](table-catalogue-moderation-withdrawals.md), [`table:catalogue.release_entries`](table-catalogue-release-entries.md), [`table:catalogue.support`](table-catalogue-support.md), [`table:catalogue.verifications`](table-catalogue-verifications.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.members`](table-preparation-members.md)
- Target of calls (inferred) · [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:hsds.graph(jsonb)`](routine-hsds-graph-f640ecc1dd.md)
