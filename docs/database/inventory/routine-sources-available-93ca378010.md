# sources.available(uuid)

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

Test whether a retained acquisition is present and unsuppressed.

**routine** · internal · `004_sources`

`(acquisition uuid) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.suppressions`](table-sources-suppressions.md)
- Target of calls (inferred) · [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.edition_receipts(uuid,uuid)`](routine-api-edition-receipts-465420451a.md), [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.retention_plan()`](routine-api-retention-plan-23caf2afc4.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_evidence(uuid,uuid)`](routine-api-visitor-evidence-b5805c9518.md), [`routine:catalogue.check_visitor_release()`](routine-catalogue-check-visitor-release-98e5c40a5c.md), [`routine:sources.assert_evidence(uuid,uuid,boolean)`](routine-sources-assert-evidence-51b3cf9477.md), [`routine:sources.describe_object(uuid,uuid)`](routine-sources-describe-object-f4d5269cad.md)
