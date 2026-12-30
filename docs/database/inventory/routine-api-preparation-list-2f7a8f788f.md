# api.preparation_list(boolean)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

List live workspaces accessible to the verified caller, optionally including recoverable trash.

**routine** · planned · `007_preparation`

`(p_trash boolean DEFAULT false) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md)
- Reads (inferred) · [`table:preparation.preparations`](table-preparation-preparations.md)
