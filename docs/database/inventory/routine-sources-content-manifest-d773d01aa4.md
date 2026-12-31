# sources.content_manifest()

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

List the frozen object identities, sizes and descriptors required for backup and restoration.

**routine** · internal · `004_sources`

`() → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:sources.contents`](table-sources-contents.md), [`table:sources.storage_locations`](table-sources-storage-locations.md)
- Target of calls (inferred) · [`routine:api.backup_manifest(uuid)`](routine-api-backup-manifest-bc3e1d5d7d.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md)
