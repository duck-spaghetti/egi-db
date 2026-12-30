# cards.calendar_versions

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

One complete approved calendar publication.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `version_id` | `uuid` | no | gen_random_uuid() | Exact frozen edition of the exception calendar. |
| `calendar_id` | `uuid` | no |  | Stable exception calendar identity. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `calendar_versions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `calendar_versions_calendar_id_fkey` · `FOREIGN KEY (calendar_id) REFERENCES cards.exception_calendars(calendar_id)`
  - 0..many children to 1 parent · [`table:cards.exception_calendars`](table-cards-exception-calendars.md)
- `calendar_versions_calendar_id_version_id_key` · `UNIQUE (calendar_id, version_id)`
- `calendar_versions_pkey` · `PRIMARY KEY (version_id)`
- `calendar_versions_reason_check` · `CHECK (access.has_text(reason))`
- `calendar_versions_calendar_id_version_id_key` · `CREATE UNIQUE INDEX calendar_versions_calendar_id_version_id_key ON cards.calendar_versions USING btree (calendar_id, version_id)`
- `calendar_versions_pkey` · `CREATE UNIQUE INDEX calendar_versions_pkey ON cards.calendar_versions USING btree (version_id)`

## Connections

- Target of reads (inferred) · [`routine:api.calendars(uuid)`](routine-api-calendars-7aed141711.md), [`routine:cards.hours(uuid,uuid,jsonb)`](routine-cards-hours-4363f6dec7.md)
- Target of references (catalogue) · [`constraint:cards.calendar_event_versions.calendar_event_versions_version_id_fkey`](table-cards-calendar-event-versions.md), [`constraint:cards.exception_calendars.active_calendar`](table-cards-exception-calendars.md), [`constraint:cards.schedule_calendar_links.schedule_calendar_links_calendar_id_version_id_fkey`](table-cards-schedule-calendar-links.md)
- Target of writes (inferred) · [`routine:api.calendar_publish(text,uuid,uuid,jsonb,text)`](routine-api-calendar-publish-38a6761d2d.md)
