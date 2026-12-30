# api.retention_plan()

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Inspect conservative 90-day eligibility and blockers without deleting bytes.

**routine** · installed, consumer migration planned · `004_sources` → `018_editorial_safeguards`

`() → TABLE(acquisition_id uuid, eligible boolean, holds text[])`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_backup EXECUTE · egi_maintenance EXECUTE

## Caller contract

Connect through `egi_evidence_backup` or `egi_maintenance`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.

Inspect holds only. Re-evaluate after a use or backup changes. A row is never authorization to delete an original.

### Example

```sql
SELECT * FROM api.retention_plan();
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/04-sources.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_contents`](table-sources-backup-contents.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.extractions`](table-sources-extractions.md), [`table:sources.suppressions`](table-sources-suppressions.md), [`table:sources.uses`](table-sources-uses.md)

## Connections

- Calls (inferred) · [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:sources.available(uuid)`](routine-sources-available-93ca378010.md), [`routine:sources.try_registry(boolean)`](routine-sources-try-registry-10286ff403.md)
- Reads (inferred) · [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_contents`](table-sources-backup-contents.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.extractions`](table-sources-extractions.md), [`table:sources.uses`](table-sources-uses.md)
