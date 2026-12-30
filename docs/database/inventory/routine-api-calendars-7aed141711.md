# api.calendars(uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/cards.md) · [Index](inventory-api.md)

List current exception calendars or an exact historical edition.

**routine** · planned · `006_cards`

`(p_version uuid DEFAULT NULL::uuid) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE · egi_reference_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md)
- Reads (inferred) · [`table:cards.calendar_event_versions`](table-cards-calendar-event-versions.md), [`table:cards.calendar_versions`](table-cards-calendar-versions.md), [`table:cards.exception_calendars`](table-cards-exception-calendars.md)
