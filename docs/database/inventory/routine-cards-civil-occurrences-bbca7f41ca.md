# cards.civil_occurrences(timestamp without time zone,text)

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Resolve possible instants for a local civil time, including clock gaps and repeated times.

**routine** · internal · `006_cards`

`(civil timestamp without time zone, zone text) → SETOF timestamp with time zone`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:cards.opening(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-opening-dba15b86b5.md)
