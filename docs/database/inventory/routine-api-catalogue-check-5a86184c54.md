# api.catalogue_check(jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/readers.md) · [Index](inventory-api.md)

Revalidate the cache identity in a fresh consistent transaction without authorizing the old token.

**routine** · planned · `012_readers`

`(p_snapshot jsonb) → boolean`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_map_reader EXECUTE

## Connections

- Calls (inferred) · [`routine:catalogue.assert_snapshot(jsonb,boolean)`](routine-catalogue-assert-snapshot-4f24dccb70.md)
