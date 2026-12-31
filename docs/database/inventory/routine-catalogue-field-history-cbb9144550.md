# catalogue.field_history(uuid[],boolean)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Resolve explicit and historical field bases for release checks, automation and authorized editorial reads.

**routine** · internal · `020_retained_decisions`

`(revisions uuid[], include_omitted boolean) → TABLE(root uuid, decision_id uuid, revision_id uuid, consumer uuid)`

sql · invoker · `plan_cache_mode=force_custom_plan, search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.value_decisions`](table-cards-value-decisions.md), [`table:catalogue.identity_aliases`](table-catalogue-identity-aliases.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.resolution_decisions`](table-catalogue-resolution-decisions.md), [`table:catalogue.resolution_members`](table-catalogue-resolution-members.md), [`table:catalogue.support`](table-catalogue-support.md), [`table:preparation.item_versions`](table-preparation-item-versions.md)
- Target of calls (inferred) · [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:catalogue.check_machine(catalogue.adoptions,uuid,text)`](routine-catalogue-check-machine-cee818641b.md), [`routine:catalogue.trace_release(uuid,boolean)`](routine-catalogue-trace-release-e34d6ca1b3.md)
