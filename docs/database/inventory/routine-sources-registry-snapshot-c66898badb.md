# sources.registry_snapshot()

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

Produce the allowlist and suppression ceiling at the current registry high-water mark.

**routine** · internal · `004_sources`

`() → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:sources.registry_policy()`](routine-sources-registry-policy-6a0d384119.md)
- Reads (inferred) · [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:sources.registry_events`](table-sources-registry-events.md), [`table:sources.suppressions`](table-sources-suppressions.md)
- Target of calls (inferred) · [`routine:api.registry_ack(uuid,text)`](routine-api-registry-ack-103b5dc71f.md), [`routine:api.registry_export()`](routine-api-registry-export-b79c4ec05d.md)
