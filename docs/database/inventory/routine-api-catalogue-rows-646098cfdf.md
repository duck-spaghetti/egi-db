# api.catalogue_rows(jsonb,jsonb,integer,integer,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/readers.md) · [Index](inventory-api.md)

Page distinct matching offers with thin markers or richer summaries.

**routine** · planned · `012_readers`

`(p_snapshot jsonb, p_filters jsonb DEFAULT '{}'::jsonb, p_limit integer DEFAULT 100, p_offset integer DEFAULT 0, p_format text DEFAULT 'map'::text) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_map_reader EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:catalogue.assert_snapshot(jsonb,boolean)`](routine-catalogue-assert-snapshot-4f24dccb70.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md), [`routine:catalogue.present(jsonb,uuid,uuid,uuid,uuid,uuid[],text)`](routine-catalogue-present-1058ad23a2.md)
