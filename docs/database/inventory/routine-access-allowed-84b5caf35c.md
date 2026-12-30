# access.allowed(uuid,text,uuid,text)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Check whether an enabled actor holds the named capability on one resource.

**routine** · internal · `002_access`

`(who uuid, domain text, target uuid, operation text) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md)
- Target of calls (inferred) · [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_read(uuid,uuid,integer)`](routine-api-ai-read-d3e87e6658.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_history(uuid,bigint,integer)`](routine-api-catalogue-history-2a620576be.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_overview(uuid)`](routine-api-catalogue-overview-487dbca362.md), [`routine:api.catalogue_snapshot(uuid,text,uuid,uuid,uuid,text,timestamp with time zone,uuid)`](routine-api-catalogue-snapshot-7483e7b875.md), [`routine:api.catalogues(boolean)`](routine-api-catalogues-e00ed06cc9.md), [`routine:api.edition_receipts(uuid,uuid)`](routine-api-edition-receipts-465420451a.md), [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.preparation_list(boolean)`](routine-api-preparation-list-2f7a8f788f.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.set_grants(text,uuid,uuid,text[])`](routine-api-set-grants-d36334733a.md), [`routine:api.source_list()`](routine-api-source-list-ae47ed6e9e.md), [`routine:api.visitor_disposal(integer)`](routine-api-visitor-disposal-32623208db.md), [`routine:api.visitor_evidence(uuid,uuid)`](routine-api-visitor-evidence-b5805c9518.md), [`routine:catalogue.automated(uuid,uuid,uuid,text)`](routine-catalogue-automated-5e424dc598.md), [`routine:catalogue.input_access(uuid,uuid,boolean,uuid,boolean)`](routine-catalogue-input-access-77fa60682c.md), [`routine:preparation.create_private(uuid,uuid,text,timestamp with time zone,uuid)`](routine-preparation-create-private-fa32fec6b3.md)
