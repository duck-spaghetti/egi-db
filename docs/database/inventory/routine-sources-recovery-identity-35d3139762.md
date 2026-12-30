# sources.recovery_identity()

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/operations.md) · [Index](inventory-sources.md)

Validate the original registered backup login independently of transaction mode and restore state.

**routine** · internal · `015_recovery_attestation`

`() → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.login_group(name,oid)`](routine-access-login-group-400e97d789.md)
- Reads (inferred) · [`table:access.actors`](table-access-actors.md)
- Target of calls (inferred) · [`routine:api.adapter_baseline()`](routine-api-adapter-baseline-ddfd4492ab.md), [`routine:sources.recovery_actor()`](routine-sources-recovery-actor-7af27bf62e.md)
