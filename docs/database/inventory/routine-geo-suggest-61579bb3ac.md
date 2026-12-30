# geo.suggest(text,text,uuid,boolean,text)

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Internal operation under the domain owner

**routine** · internal · `005_references`

`(query text, street text DEFAULT NULL::text, snapshot uuid DEFAULT NULL::uuid, allow_approximate_coordinates boolean DEFAULT false, input_revision text DEFAULT NULL::text) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:geo.search_results(text,text,uuid,boolean,text)`](routine-geo-search-results-567ce9f0d0.md)
- Reads (inferred) · [`table:geo.streets`](table-geo-streets.md)
- Target of calls (inferred) · [`routine:api.address_suggest(text,text,uuid,boolean,text)`](routine-api-address-suggest-5f46ee2f23.md)
