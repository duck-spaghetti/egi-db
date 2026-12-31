# preparation.note(uuid,uuid,text,text,jsonb)

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Record an attributed preparation event and advance working state.

**routine** · internal · `007_preparation`

`(pid uuid, who uuid, operation text, note text, payload jsonb) → bigint`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md), [`routine:api.position_review(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-position-review-d346eb7c72.md), [`routine:api.preparation_ingest(uuid,uuid,uuid,uuid,uuid,bytea,jsonb)`](routine-api-preparation-ingest-857755a211.md), [`routine:api.preparation_link(uuid,uuid,bigint,uuid)`](routine-api-preparation-link-af6eb61a1a.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_relate(uuid,uuid,uuid,text,bigint,text)`](routine-api-preparation-relate-48ec87c0e7.md), [`routine:api.preparation_rename(uuid,uuid,bigint,text,text)`](routine-api-preparation-rename-0822e78e83.md), [`routine:api.preparation_run(uuid,uuid,text,text,jsonb,jsonb)`](routine-api-preparation-run-ed09e107d4.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.preparation_trash(uuid,bigint,boolean,text)`](routine-api-preparation-trash-de97e8be0f.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:preparation."freeze"(uuid,uuid,text,uuid[])`](routine-preparation-freeze-5dc6572950.md)
- Writes (inferred) · [`table:preparation.history`](table-preparation-history.md), [`table:preparation.preparations`](table-preparation-preparations.md)
