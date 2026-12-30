# cards.schedule_set(uuid,uuid,text,uuid)

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Choose applicable schedules using the category, contact and explicit site override.

**routine** · internal · `006_cards`

`(rev uuid, binding uuid, category text, contact uuid) → SETOF cards.schedules`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:cards.components`](table-cards-components.md), [`table:cards.schedules`](table-cards-schedules.md), [`table:cards.service_at_location`](table-cards-service-at-location.md)
- Target of calls (inferred) · [`routine:cards.open_state(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-open-state-54df405ddd.md), [`routine:cards.opening(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-opening-dba15b86b5.md)
