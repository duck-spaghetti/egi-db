# geo.address(text,text,uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Resolve a requested street or civic against the exact reference with prepared display labels.

**routine** · internal · `005_references`

`(street text, civic text DEFAULT NULL::text, snapshot uuid DEFAULT NULL::uuid, allow_approximate_coordinates boolean DEFAULT false) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:geo.address_source(text,text,uuid,boolean)`](routine-geo-address-source-a7056f890f.md)
- Reads (inferred) · [`table:geo.streets`](table-geo-streets.md)
- Target of calls (inferred) · [`routine:geo.map_address(text,text,uuid,boolean)`](routine-geo-map-address-04707a4cec.md), [`routine:geo.suggest(text,text,uuid,boolean,text)`](routine-geo-suggest-61579bb3ac.md)
