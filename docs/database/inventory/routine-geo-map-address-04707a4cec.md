# geo.map_address(text,text,uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Present an address lookup using the field and coordinate conventions of the Map reader.

**routine** · internal · `005_references`

`(street text, civic text DEFAULT NULL::text, snapshot uuid DEFAULT NULL::uuid, allow_approximate_coordinates boolean DEFAULT false) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:geo.address(text,text,uuid,boolean)`](routine-geo-address-6d29135c65.md)
- Target of calls (inferred) · [`routine:api.address_lookup(text,text,uuid,boolean)`](routine-api-address-lookup-c45ea1bb1c.md)
