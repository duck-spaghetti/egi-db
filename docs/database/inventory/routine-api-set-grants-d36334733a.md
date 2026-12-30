# api.set_grants(text,uuid,uuid,text[])

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Replace the exact capability set for an actor on a single scope.

**routine** · planned · `002_access`

`(p_kind text, p_resource uuid, p_actor uuid, p_rights text[]) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md), [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.scopes`](table-access-scopes.md)
- Writes (inferred) · [`table:access.events`](table-access-events.md), [`table:access.grants`](table-access-grants.md)
