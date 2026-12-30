# api.registry_export()

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Export the effective rights ceiling and suppressions for encrypted storage.

**routine** · planned · `004_sources`

`() → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_backup EXECUTE

## Connections

- Calls (inferred) · [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:sources.registry_snapshot()`](routine-sources-registry-snapshot-c66898badb.md)
- Reads (inferred) · [`table:sources.registry_events`](table-sources-registry-events.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)
