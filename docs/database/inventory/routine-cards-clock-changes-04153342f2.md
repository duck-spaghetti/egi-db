# cards.clock_changes(text,timestamp with time zone,timestamp with time zone)

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Find timezone offset transitions inside the schedule evaluation interval.

**routine** · internal · `006_cards`

`(zone text, lo timestamp with time zone, hi timestamp with time zone) → SETOF timestamp with time zone`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:cards.opening(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-opening-dba15b86b5.md)
