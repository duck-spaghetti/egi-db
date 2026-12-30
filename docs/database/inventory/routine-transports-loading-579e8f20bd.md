# transports.loading(uuid)

[Home](../../README.md) · [Domain](../../domains/transports.md) · [Contract](../../contracts/transports.md) · [Index](inventory-transports.md)

Bind the staging UUID to its actor, backend and current transaction.

**routine** · internal · `003_transports`

`(p_load uuid) → transports.versions`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md)
- Mentions (inferred) · [`table:transports.versions`](table-transports-versions.md)
- Reads (inferred) · [`table:transports.versions`](table-transports-versions.md)
- Target of calls (inferred) · [`routine:api.transport_append(uuid,text,jsonb)`](routine-api-transport-append-647a79bbfe.md), [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md)
