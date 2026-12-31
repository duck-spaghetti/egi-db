# cards.open_state(uuid,uuid,timestamp with time zone,text,uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Evaluate one service, intake or contact schedule at the requested instant and site.

**routine** · internal · `006_cards`

`(rev uuid, binding uuid, instant timestamp with time zone, category text, contact uuid, weekly boolean) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:cards.schedule_set(uuid,uuid,text,uuid)`](routine-cards-schedule-set-9102281b0a.md)
- Mentions (inferred) · [`table:cards.schedule_days`](table-cards-schedule-days.md), [`table:cards.schedules`](table-cards-schedules.md)
- Reads (inferred) · [`table:cards.calendar_event_versions`](table-cards-calendar-event-versions.md), [`table:cards.exception_intervals`](table-cards-exception-intervals.md), [`table:cards.schedule_calendar_links`](table-cards-schedule-calendar-links.md), [`table:cards.schedule_days`](table-cards-schedule-days.md), [`table:cards.schedule_exception_effects`](table-cards-schedule-exception-effects.md), [`table:cards.schedule_intervals`](table-cards-schedule-intervals.md), [`table:cards.service_revisions`](table-cards-service-revisions.md)
- Target of calls (inferred) · [`routine:cards.opening(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-opening-dba15b86b5.md), [`routine:catalogue.matching(jsonb,uuid,uuid,uuid,jsonb)`](routine-catalogue-matching-bacb72be6f.md), [`routine:catalogue.present(jsonb,uuid,uuid,uuid,uuid,uuid[],text)`](routine-catalogue-present-1058ad23a2.md)
