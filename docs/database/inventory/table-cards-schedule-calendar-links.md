# cards.schedule_calendar_links

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Exact shared calendar version adopted by a schedule.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `schedule_id` | `uuid` | no |  | Exact schedule component for this revision. |
| `calendar_id` | `uuid` | no |  | Stable exception calendar identity. |
| `version_id` | `uuid` | no |  | Exact frozen edition of the exception calendar. |

## Keys and rules

- `schedule_calendar_links_calendar_id_version_id_fkey` · `FOREIGN KEY (calendar_id, version_id) REFERENCES cards.calendar_versions(calendar_id, version_id)`
  - 0..many children to 1 parent · [`table:cards.calendar_versions`](table-cards-calendar-versions.md)
- `schedule_calendar_links_pkey` · `PRIMARY KEY (revision_id, schedule_id, calendar_id)`
- `schedule_calendar_links_revision_id_schedule_id_fkey` · `FOREIGN KEY (revision_id, schedule_id) REFERENCES cards.schedules(revision_id, component_id)`
  - 0..many children to 1 parent · [`table:cards.schedules`](table-cards-schedules.md)
- `schedule_calendar_links_revision_id_schedule_id_version_id_key` · `UNIQUE (revision_id, schedule_id, version_id)`
- `schedule_calendar_links_pkey` · `CREATE UNIQUE INDEX schedule_calendar_links_pkey ON cards.schedule_calendar_links USING btree (revision_id, schedule_id, calendar_id)`
- `schedule_calendar_links_revision_id_schedule_id_version_id_key` · `CREATE UNIQUE INDEX schedule_calendar_links_revision_id_schedule_id_version_id_key ON cards.schedule_calendar_links USING btree (revision_id, schedule_id, version_id)`

## Connections

- Target of reads (inferred) · [`routine:cards.open_state(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-open-state-54df405ddd.md), [`routine:catalogue.weekly(uuid,uuid,jsonb)`](routine-catalogue-weekly-9d13a0a893.md)
- Target of references (catalogue) · [`constraint:cards.schedule_exception_effects.schedule_exception_effects_revision_id_schedule_id_version_fkey`](table-cards-schedule-exception-effects.md)
- Target of writes (inferred) · [`routine:cards.hours(uuid,uuid,jsonb)`](routine-cards-hours-4363f6dec7.md)
