# access.register_machine(name,text)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Bind a service actor to one existing unprivileged database login. Operator only.

**routine** · internal · `002_access`

`(login name, display text) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.login_group(name,oid)`](routine-access-login-group-400e97d789.md)
- Writes (inferred) · [`table:access.actors`](table-access-actors.md)
