# sources.record_revocation()

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

Require a registry marker for protected losses of authority and append the event.

**routine** · internal · `004_sources` → `018_editorial_safeguards`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:sources.try_registry(boolean)`](routine-sources-try-registry-10286ff403.md)
- Reads (inferred) · [`table:access.restore_gate`](table-access-restore-gate.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)
- Target of invokes (catalogue) · [`trigger:access.actors.record_disable`](table-access-actors.md), [`trigger:access.grants.record_revoke`](table-access-grants.md), [`trigger:sources.suppressions.record_suppression`](table-sources-suppressions.md)
- Writes (inferred) · [`table:sources.registry_events`](table-sources-registry-events.md)
