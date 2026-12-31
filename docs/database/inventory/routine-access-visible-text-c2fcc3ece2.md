# access.visible_text(text)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Editorial](../../contracts/editorial.md) · [Sync](../../contracts/sync-json.md) · [Sources](../../contracts/sources.md) · [Index](inventory-access.md)

Check for text beyond spaces, controls and invisible separators without changing user input.

**routine** · internal · `019_editorial_lineage` → `020_retained_decisions`

`(value text) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:api.evidence_begin(uuid,uuid,jsonb)`](routine-api-evidence-begin-d9f7f7e471.md), [`routine:api.preparation_rename(uuid,uuid,bigint,text,text)`](routine-api-preparation-rename-0822e78e83.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.sync_stage(uuid,uuid,jsonb)`](routine-api-sync-stage-9beab0fda4.md), [`routine:preparation.create_private(uuid,uuid,text,timestamp with time zone,uuid)`](routine-preparation-create-private-fa32fec6b3.md)
