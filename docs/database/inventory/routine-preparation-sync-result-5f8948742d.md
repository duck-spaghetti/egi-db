# preparation.sync_result(uuid)

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Assemble confirmed per-key outcomes, including conflicts, omissions and failures.

**routine** · internal · `007_preparation`

`(sync uuid) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:preparation.sync_entries`](table-preparation-sync-entries.md), [`table:preparation.sync_versions`](table-preparation-sync-versions.md)
- Target of calls (inferred) · [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.sync_history(uuid,uuid,integer)`](routine-api-sync-history-e4446ca785.md)
