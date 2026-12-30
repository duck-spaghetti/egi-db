# preparation.assertion_source(uuid,uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Resolve a source assertion in an authorized preparation and optionally verify access to evidence.

**routine** · internal · `007_preparation`

`(pid uuid, assertion uuid, writing boolean) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:preparation.require_acquisition(uuid,uuid,boolean)`](routine-preparation-require-acquisition-8f0b7afef8.md)
- Reads (inferred) · [`table:preparation.assertions`](table-preparation-assertions.md), [`table:preparation.locators`](table-preparation-locators.md), [`table:preparation.record_versions`](table-preparation-record-versions.md)
- Target of calls (inferred) · [`routine:api.ai_request(uuid,uuid,uuid)`](routine-api-ai-request-d5a54343f0.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:cards.decide(uuid,uuid,uuid,text,jsonb,uuid[],uuid,text[])`](routine-cards-decide-fdfd12113e.md)
