# sources.recovery_actor()

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/operations.md) · [Index](inventory-sources.md)

Resolve the dedicated unprivileged backup login even while normal access is closed.

**routine** · internal · `013_operations`

`() → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.login_group(name,oid)`](routine-access-login-group-400e97d789.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md)
- Reads (inferred) · [`table:access.actors`](table-access-actors.md)
- Target of calls (inferred) · [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md)
