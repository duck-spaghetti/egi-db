# access.allowed(uuid,text,uuid,text)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Internal operation under the domain owner

**routine** · internal · `002_access`

`(who uuid, domain text, target uuid, operation text) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md)
- Target of calls (inferred) · [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:api.ai_read(uuid,uuid,integer)`](routine-api-ai-read-d3e87e6658.md), [`routine:api.edition_receipts(uuid,uuid)`](routine-api-edition-receipts-465420451a.md), [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.preparation_list(boolean)`](routine-api-preparation-list-2f7a8f788f.md), [`routine:api.set_grants(text,uuid,uuid,text[])`](routine-api-set-grants-d36334733a.md), [`routine:api.source_list()`](routine-api-source-list-ae47ed6e9e.md), [`routine:preparation.create_private(uuid,uuid,text,timestamp with time zone,uuid)`](routine-preparation-create-private-fa32fec6b3.md)
