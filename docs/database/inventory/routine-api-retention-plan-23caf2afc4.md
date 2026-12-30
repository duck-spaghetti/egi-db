# api.retention_plan()

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Inspect conservative 90-day eligibility and blockers without deleting bytes.

**routine** · planned · `004_sources`

`() → TABLE(acquisition_id uuid, eligible boolean, holds text[])`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_backup EXECUTE · egi_maintenance EXECUTE

## Connections

- Calls (inferred) · [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:sources.available(uuid)`](routine-sources-available-93ca378010.md)
- Reads (inferred) · [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_contents`](table-sources-backup-contents.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.extractions`](table-sources-extractions.md), [`table:sources.uses`](table-sources-uses.md)
