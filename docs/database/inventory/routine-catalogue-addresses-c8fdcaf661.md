# catalogue.addresses(jsonb,uuid,uuid,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/readers.md) · [Index](inventory-catalogue.md)

Project permitted addresses and positions for one location binding.

**routine** · internal · `012_readers`

`(ctx jsonb, lid uuid, bid uuid, bver uuid, loc uuid) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.hidden(uuid,text,uuid)`](routine-access-hidden-c06bf960ff.md)
- Reads (inferred) · [`table:cards.addresses`](table-cards-addresses.md)
- Target of calls (inferred) · [`routine:catalogue.places(jsonb,uuid,uuid,boolean)`](routine-catalogue-places-f78287aa35.md)
