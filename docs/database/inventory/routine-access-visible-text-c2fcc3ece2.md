# access.visible_text(text)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/publication.md) · [Index](inventory-access.md)

Check for text beyond spaces, controls and invisible separators without changing user input.

**routine** · internal · `019_editorial_lineage`

`(value text) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:api.evidence_begin(uuid,uuid,jsonb)`](routine-api-evidence-begin-d9f7f7e471.md), [`routine:api.preparation_rename(uuid,uuid,bigint,text,text)`](routine-api-preparation-rename-0822e78e83.md), [`routine:api.sync_stage(uuid,uuid,jsonb)`](routine-api-sync-stage-9beab0fda4.md)
