# access.hidden(uuid,text,uuid)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Read the effective visibility decision for one typed target inside the catalogue.

**routine** · internal · `002_access`

`(catalogue uuid, target_kind text, target uuid) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:access.visibility_policies`](table-access-visibility-policies.md)
- Target of calls (inferred) · [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:catalogue."position"(jsonb,uuid,uuid,uuid,uuid,uuid)`](routine-catalogue-position-acc0ec283d.md), [`routine:catalogue.addresses(jsonb,uuid,uuid,uuid,uuid)`](routine-catalogue-addresses-c8fdcaf661.md), [`routine:catalogue.matching(jsonb,uuid,uuid,uuid,jsonb)`](routine-catalogue-matching-bacb72be6f.md), [`routine:catalogue.places(jsonb,uuid,uuid,boolean)`](routine-catalogue-places-f78287aa35.md), [`routine:catalogue.visible(uuid,uuid)`](routine-catalogue-visible-b68977b35b.md), [`routine:hsds.graph(jsonb)`](routine-hsds-graph-f640ecc1dd.md)
