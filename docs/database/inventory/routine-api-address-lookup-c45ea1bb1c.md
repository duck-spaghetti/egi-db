# api.address_lookup(text,text,uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Resolve one exact or free civic with optional estimates and an explicit map point.

**routine** · planned · `005_references`

`(street text, civic text DEFAULT NULL::text, snapshot uuid DEFAULT NULL::uuid, allow_approximate_coordinates boolean DEFAULT false) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE · egi_map_reader EXECUTE · egi_reference_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:geo.map_address(text,text,uuid,boolean)`](routine-geo-map-address-04707a4cec.md)
