# catalogue.attribution(jsonb,uuid)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/readers.md) · [Index](inventory-catalogue.md)

Identify source credit for the selected support without exposing private evidence.

**routine** · internal · `012_readers`

`(ctx jsonb, lv uuid) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:access.source_admissions`](table-access-source-admissions.md), [`table:catalogue.support`](table-catalogue-support.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md), [`table:sources.registry`](table-sources-registry.md)
- Target of calls (inferred) · [`routine:catalogue.present(jsonb,uuid,uuid,uuid,uuid,uuid[],text)`](routine-catalogue-present-1058ad23a2.md)
