# geo.address_source(text,text,uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Determine civic membership, match confidence and a permitted position from source reference data.

**routine** · internal · `005_references`

`(street text, civic text DEFAULT NULL::text, snapshot uuid DEFAULT NULL::uuid, allow_approximate_coordinates boolean DEFAULT false) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:geo.civic_key(text)`](routine-geo-civic-key-da32d4205f.md), [`routine:geo.civic_label(text,text,text,text,text)`](routine-geo-civic-label-3687684137.md), [`routine:geo.pin(uuid)`](routine-geo-pin-90c6475ca2.md), [`routine:geo.status()`](routine-geo-status-5aa2238e32.md)
- Mentions (inferred) · [`table:geo.civic_numbers`](table-geo-civic-numbers.md), [`table:geo.streets`](table-geo-streets.md)
- Reads (inferred) · [`table:geo.civic_numbers`](table-geo-civic-numbers.md), [`table:geo.streets`](table-geo-streets.md)
- Target of calls (inferred) · [`routine:geo.address(text,text,uuid,boolean)`](routine-geo-address-6d29135c65.md)
