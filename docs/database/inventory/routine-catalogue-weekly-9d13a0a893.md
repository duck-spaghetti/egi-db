# catalogue.weekly(uuid,uuid,jsonb)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/readers.md) · [Index](inventory-catalogue.md)

Present weekly schedules without exposing protected contact details.

**routine** · internal · `012_readers`

`(rev uuid, bid uuid, contacts jsonb) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:cards.components`](table-cards-components.md), [`table:cards.schedule_calendar_links`](table-cards-schedule-calendar-links.md), [`table:cards.schedule_days`](table-cards-schedule-days.md), [`table:cards.schedule_intervals`](table-cards-schedule-intervals.md), [`table:cards.schedules`](table-cards-schedules.md)
- Target of calls (inferred) · [`routine:catalogue.details(jsonb,uuid,uuid,uuid,jsonb)`](routine-catalogue-details-340c92487f.md)
