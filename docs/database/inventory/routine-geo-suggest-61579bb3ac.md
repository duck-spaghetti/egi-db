# geo.suggest(text,text,uuid,boolean,text)

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Assemble street type refinements and bounded street or civic suggestions with the selected snapshot.

**routine** · internal · `005_references`

`(query text, street text DEFAULT NULL::text, snapshot uuid DEFAULT NULL::uuid, allow_approximate_coordinates boolean DEFAULT false, input_revision text DEFAULT NULL::text) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:geo.address(text,text,uuid,boolean)`](routine-geo-address-6d29135c65.md), [`routine:geo.civic_key(text)`](routine-geo-civic-key-da32d4205f.md), [`routine:geo.civic_label(text,text,text,text,text)`](routine-geo-civic-label-3687684137.md), [`routine:geo.pin(uuid)`](routine-geo-pin-90c6475ca2.md), [`routine:geo.search_key(text)`](routine-geo-search-key-4c5eee6c7b.md), [`routine:geo.split_civic(text)`](routine-geo-split-civic-c1576cb91d.md), [`routine:geo.status()`](routine-geo-status-5aa2238e32.md), [`routine:geo.street_candidates(uuid,text)`](routine-geo-street-candidates-45610f03c1.md)
- Mentions (inferred) · [`table:geo.streets`](table-geo-streets.md)
- Reads (inferred) · [`table:geo.civic_numbers`](table-geo-civic-numbers.md), [`table:geo.streets`](table-geo-streets.md)
- Target of calls (inferred) · [`routine:api.address_suggest(text,text,uuid,boolean,text)`](routine-api-address-suggest-5f46ee2f23.md)
