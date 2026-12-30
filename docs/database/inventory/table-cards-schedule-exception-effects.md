# cards.schedule_exception_effects

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Interpreted effect of a confirmed event on one schedule.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `schedule_id` | `uuid` | no |  | Exact schedule component for this revision. |
| `version_id` | `uuid` | no |  | Exact frozen edition of the exception calendar. |
| `event_id` | `uuid` | no |  | Event with an explicit interpretation. |
| `effect` | `text` | no |  | Interpretation of a confirmed event for this schedule. |

## Keys and rules

- `schedule_exception_effects_effect_check` · `CHECK ((effect = ANY (ARRAY['closed'::text, 'replace'::text, 'add'::text])))`
- `schedule_exception_effects_pkey` · `PRIMARY KEY (revision_id, schedule_id, version_id, event_id)`
- `schedule_exception_effects_revision_id_schedule_id_version_fkey` · `FOREIGN KEY (revision_id, schedule_id, version_id) REFERENCES cards.schedule_calendar_links(revision_id, schedule_id, version_id)`
  - 0..many children to 1 parent · [`table:cards.schedule_calendar_links`](table-cards-schedule-calendar-links.md)
- `schedule_exception_effects_version_id_event_id_fkey` · `FOREIGN KEY (version_id, event_id) REFERENCES cards.calendar_event_versions(version_id, event_id)`
  - 0..many children to 1 parent · [`table:cards.calendar_event_versions`](table-cards-calendar-event-versions.md)
- `schedule_exception_effects_pkey` · `CREATE UNIQUE INDEX schedule_exception_effects_pkey ON cards.schedule_exception_effects USING btree (revision_id, schedule_id, version_id, event_id)`

## Connections

- Target of reads (inferred) · [`routine:cards.open_state(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-open-state-54df405ddd.md)
- Target of references (catalogue) · [`constraint:cards.exception_intervals.exception_intervals_revision_id_schedule_id_version_id_eve_fkey`](table-cards-exception-intervals.md)
- Target of writes (inferred) · [`routine:cards.hours(uuid,uuid,jsonb)`](routine-cards-hours-4363f6dec7.md)
