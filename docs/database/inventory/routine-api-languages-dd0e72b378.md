# api.languages()

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

List registered languages and text directions.

**routine** · planned · `005_references`

`() → TABLE(code text, native_name text, english_name text, direction text)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE · egi_map_reader EXECUTE · egi_reference_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md)
- Reads (inferred) · [`table:i18n.languages`](table-i18n-languages.md)
