# sources.registry_policy()

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

Describe enabled catalogue policy versions and recoverable preparations for the independent registry.

**routine** · internal · `004_sources` → `013_operations`

`() → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:preparation.preparations`](table-preparation-preparations.md)
- Target of calls (inferred) · [`routine:api.backup_manifest(uuid)`](routine-api-backup-manifest-bc3e1d5d7d.md), [`routine:sources.registry_snapshot()`](routine-sources-registry-snapshot-c66898badb.md)
