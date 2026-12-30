# api.territories()

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

List current territory names and their exact revision identifiers.

**routine** · planned · `005_references`

`() → TABLE(territory_id uuid, revision_id uuid, code text, name text)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE · egi_map_reader EXECUTE · egi_reference_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md)
- Reads (inferred) · [`table:geo.territories`](table-geo-territories.md), [`table:geo.territory_revisions`](table-geo-territory-revisions.md)
