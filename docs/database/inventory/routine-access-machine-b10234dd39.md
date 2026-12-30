# access.machine()

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Internal operation under the domain owner

**routine** · internal · `002_access`

`() → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md)
- Reads (inferred) · [`table:access.actors`](table-access-actors.md)
- Target of calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:api.transport_begin_load(text,text,text,text,jsonb)`](routine-api-transport-begin-load-9b2f9a2a1a.md), [`routine:api.transport_version(text,text)`](routine-api-transport-version-44851407cd.md), [`routine:transports.exact(text,text)`](routine-transports-exact-8d7510359e.md), [`routine:transports.loading(uuid)`](routine-transports-loading-579e8f20bd.md)
