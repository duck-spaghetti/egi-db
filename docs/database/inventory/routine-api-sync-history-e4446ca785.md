# api.sync_history(uuid,uuid,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Inspect confirmed batches, retained discrepancies and selective retries.

**routine** · planned · `007_preparation`

`(p_preparation uuid, p_version uuid DEFAULT NULL::uuid, p_limit integer DEFAULT 50) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.sync_result(uuid)`](routine-preparation-sync-result-5f8948742d.md)
- Reads (inferred) · [`table:preparation.sync_versions`](table-preparation-sync-versions.md)
