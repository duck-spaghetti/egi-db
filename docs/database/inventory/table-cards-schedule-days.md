# cards.schedule_days

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Coverage and certainty for one declared weekday.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `schedule_id` | `uuid` | no |  | Exact schedule component for this revision. |
| `weekday` | `smallint` | no |  | ISO weekday from Monday 1 through Sunday 7. |
| `state` | `text` | no |  | Intervals, explicitly closed, or unknown. |
| `completeness` | `text` | no |  | Whether absence may imply closure instead of an unknown schedule. |

## Keys and rules

- `schedule_days_completeness_check` · `CHECK ((completeness = ANY (ARRAY['complete'::text, 'partial'::text, 'unknown'::text])))`
- `schedule_days_pkey` · `PRIMARY KEY (revision_id, schedule_id, weekday)`
- `schedule_days_revision_id_schedule_id_fkey` · `FOREIGN KEY (revision_id, schedule_id) REFERENCES cards.schedules(revision_id, component_id)`
  - 0..many children to 1 parent · [`table:cards.schedules`](table-cards-schedules.md)
- `schedule_days_state_check` · `CHECK ((state = ANY (ARRAY['intervals'::text, 'closed'::text, 'unknown'::text])))`
- `schedule_days_weekday_check` · `CHECK (((weekday >= 1) AND (weekday <= 7)))`
- `schedule_days_pkey` · `CREATE UNIQUE INDEX schedule_days_pkey ON cards.schedule_days USING btree (revision_id, schedule_id, weekday)`

## Connections

- Target of mentions (inferred) · [`routine:cards.open_state(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-open-state-54df405ddd.md)
- Target of reads (inferred) · [`routine:cards.open_state(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-open-state-54df405ddd.md), [`routine:catalogue.weekly(uuid,uuid,jsonb)`](routine-catalogue-weekly-9d13a0a893.md)
- Target of references (catalogue) · [`constraint:cards.schedule_intervals.schedule_intervals_revision_id_schedule_id_weekday_fkey`](table-cards-schedule-intervals.md)
- Target of writes (inferred) · [`routine:cards.hours(uuid,uuid,jsonb)`](routine-cards-hours-4363f6dec7.md)
