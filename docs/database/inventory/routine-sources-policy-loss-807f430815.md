# sources.policy_loss()

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/operations.md) · [Index](inventory-sources.md)

Record a recoverable restriction change when a live backup could predate it.

**routine** · internal · `013_operations`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md)
- Reads (inferred) · [`table:access.restore_gate`](table-access-restore-gate.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)
- Target of invokes (catalogue) · [`trigger:catalogue.catalogues.fence_policy`](table-catalogue-catalogues.md), [`trigger:preparation.preparations.fence_trash`](table-preparation-preparations.md)
- Writes (inferred) · [`table:sources.registry_events`](table-sources-registry-events.md)
