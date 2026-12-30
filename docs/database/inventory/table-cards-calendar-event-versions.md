# cards.calendar_event_versions

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Exact advisory or confirmed event and inclusive dates.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `version_id` | `uuid` | no |  | Exact frozen edition of the exception calendar. |
| `event_id` | `uuid` | no |  | Stable calendar event identity. |
| `name` | `text` | no |  | Display name preserved as entered. |
| `description` | `text` | yes |  | Optional descriptive text in the original language. |
| `event_kind` | `text` | no |  | Advisory warning or confirmed event requiring an interpreted effect. |
| `date_from` | `date` | no |  | First affected local calendar date, inclusive. |
| `date_until` | `date` | no |  | Last affected local calendar date, inclusive. |

## Keys and rules

- `calendar_event_versions_check` · `CHECK ((isfinite(date_from) AND isfinite(date_until) AND (date_from <= date_until)))`
- `calendar_event_versions_event_kind_check` · `CHECK ((event_kind = ANY (ARRAY['advisory'::text, 'confirmed'::text])))`
- `calendar_event_versions_name_check` · `CHECK (access.has_text(name))`
- `calendar_event_versions_pkey` · `PRIMARY KEY (version_id, event_id)`
- `calendar_event_versions_version_id_fkey` · `FOREIGN KEY (version_id) REFERENCES cards.calendar_versions(version_id)`
  - 0..many children to 1 parent · [`table:cards.calendar_versions`](table-cards-calendar-versions.md)
- `calendar_event_versions_pkey` · `CREATE UNIQUE INDEX calendar_event_versions_pkey ON cards.calendar_event_versions USING btree (version_id, event_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON cards.calendar_event_versions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of reads (inferred) · [`routine:api.calendars(uuid)`](routine-api-calendars-7aed141711.md), [`routine:cards.hours(uuid,uuid,jsonb)`](routine-cards-hours-4363f6dec7.md), [`routine:cards.open_state(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-open-state-54df405ddd.md)
- Target of references (catalogue) · [`constraint:cards.schedule_exception_effects.schedule_exception_effects_version_id_event_id_fkey`](table-cards-schedule-exception-effects.md)
- Target of writes (inferred) · [`routine:api.calendar_publish(text,uuid,uuid,jsonb,text)`](routine-api-calendar-publish-38a6761d2d.md)
