# cards.save_addresses(uuid,jsonb)

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Record addresses of a place revision with stable component identifiers.

**routine** · internal · `006_cards`

`(rev uuid, addresses jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:cards.elements(jsonb,integer)`](routine-cards-elements-7875d88ecd.md)
- Reads (inferred) · [`table:geo.address_builds`](table-geo-address-builds.md), [`table:geo.civic_numbers`](table-geo-civic-numbers.md)
- Target of calls (inferred) · [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md)
- Writes (inferred) · [`table:cards.addresses`](table-cards-addresses.md)
