# api.backup_finish(uuid,jsonb,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Record evidence of secondary backup against the frozen manifest.

**routine** · planned · `004_sources`

`(p_backup uuid, p_manifest jsonb, p_receipt text) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_backup EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md)
- Mentions (inferred) · [`table:sources.backup_sets`](table-sources-backup-sets.md)
- Reads (inferred) · [`table:sources.backup_sets`](table-sources-backup-sets.md)
- Writes (inferred) · [`table:sources.backup_sets`](table-sources-backup-sets.md)
