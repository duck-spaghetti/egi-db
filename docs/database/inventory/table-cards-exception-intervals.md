# cards.exception_intervals

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Additional or replacement civil-clock interval on an event day.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `schedule_id` | `uuid` | no |  | Exact schedule component for this revision. |
| `version_id` | `uuid` | no |  | Exact frozen edition of the exception calendar. |
| `event_id` | `uuid` | no |  | Event supplying the additional or replacement intervals. |
| `opens` | `time without time zone` | no |  | Inclusive opening time on the local start day. |
| `closes` | `time without time zone` | no |  | Exclusive closing time in the declared time zone. |
| `end_day_offset` | `smallint` | no |  | Zero for same-day closing, one for next-day closing. Maximum span is 24 hours. |

## Keys and rules

- `exception_intervals_check` · `CHECK ((((end_day_offset = 0) AND (opens < closes)) OR ((end_day_offset = 1) AND (closes <= opens))))`
- `exception_intervals_closes_check` · `CHECK ((closes < '24:00:00'::time without time zone))`
- `exception_intervals_end_day_offset_check` · `CHECK ((end_day_offset = ANY (ARRAY[0, 1])))`
- `exception_intervals_opens_check` · `CHECK ((opens < '24:00:00'::time without time zone))`
- `exception_intervals_pkey` · `PRIMARY KEY (revision_id, schedule_id, version_id, event_id, opens, closes, end_day_offset)`
- `exception_intervals_revision_id_schedule_id_version_id_eve_fkey` · `FOREIGN KEY (revision_id, schedule_id, version_id, event_id) REFERENCES cards.schedule_exception_effects(revision_id, schedule_id, version_id, event_id)`
  - 0..many children to 1 parent · [`table:cards.schedule_exception_effects`](table-cards-schedule-exception-effects.md)
- `exception_intervals_pkey` · `CREATE UNIQUE INDEX exception_intervals_pkey ON cards.exception_intervals USING btree (revision_id, schedule_id, version_id, event_id, opens, closes, end_day_offset)`

## Connections

- Target of reads (inferred) · [`routine:cards.open_state(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-open-state-54df405ddd.md), [`routine:cards.opening(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-opening-dba15b86b5.md)
- Target of writes (inferred) · [`routine:cards.hours(uuid,uuid,jsonb)`](routine-cards-hours-4363f6dec7.md)
