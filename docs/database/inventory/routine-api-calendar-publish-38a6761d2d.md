# api.calendar_publish(text,uuid,uuid,jsonb,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/cards.md) · [Index](inventory-api.md)

Publish one complete attributed exception calendar against the expected version.

**routine** · planned · `006_cards`

`(p_code text, p_expected uuid, p_territory uuid, p_events jsonb, p_reason text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md)
- Mentions (inferred) · [`table:cards.exception_calendars`](table-cards-exception-calendars.md)
- Reads (inferred) · [`table:cards.exception_calendars`](table-cards-exception-calendars.md)
- Writes (inferred) · [`table:cards.calendar_event_versions`](table-cards-calendar-event-versions.md), [`table:cards.calendar_versions`](table-cards-calendar-versions.md), [`table:cards.exception_calendars`](table-cards-exception-calendars.md)
