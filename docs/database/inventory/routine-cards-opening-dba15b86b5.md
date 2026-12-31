# cards.opening(uuid,uuid,timestamp with time zone,text,uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Assemble the operating result and optional weekly representation for a verified target.

**routine** · internal · `006_cards`

`(rev uuid, binding uuid, instant timestamp with time zone, category text DEFAULT 'service'::text, contact uuid DEFAULT NULL::uuid, weekly boolean DEFAULT false) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:cards.civil_occurrences(timestamp without time zone,text)`](routine-cards-civil-occurrences-bbca7f41ca.md), [`routine:cards.clock_changes(text,timestamp with time zone,timestamp with time zone)`](routine-cards-clock-changes-04153342f2.md), [`routine:cards.open_state(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-open-state-54df405ddd.md), [`routine:cards.schedule_set(uuid,uuid,text,uuid)`](routine-cards-schedule-set-9102281b0a.md)
- Reads (inferred) · [`table:cards.exception_intervals`](table-cards-exception-intervals.md), [`table:cards.schedule_intervals`](table-cards-schedule-intervals.md)
- Target of calls (inferred) · [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:catalogue.places(jsonb,uuid,uuid,boolean)`](routine-catalogue-places-f78287aa35.md), [`routine:catalogue.present(jsonb,uuid,uuid,uuid,uuid,uuid[],text)`](routine-catalogue-present-1058ad23a2.md)
