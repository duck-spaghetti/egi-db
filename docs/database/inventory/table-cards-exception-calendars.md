# cards.exception_calendars

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Shared calendar, optionally bounded to one territory.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `calendar_id` | `uuid` | no | gen_random_uuid() | Stable exception calendar identity. |
| `code` | `text` | no |  | Stable machine-readable code in this scope. |
| `territory_id` | `uuid` | yes |  | Geographic scope. Null leaves this rule independent of territory. |
| `head` | `uuid` | no |  | Currently selected immutable revision. |

## Keys and rules

- `active_calendar` · `FOREIGN KEY (calendar_id, head) REFERENCES cards.calendar_versions(calendar_id, version_id) DEFERRABLE INITIALLY DEFERRED`
  - 0..1 children to 1 parent · [`table:cards.calendar_versions`](table-cards-calendar-versions.md)
- `exception_calendars_code_check` · `CHECK (access.has_text(code))`
- `exception_calendars_code_key` · `UNIQUE (code)`
- `exception_calendars_pkey` · `PRIMARY KEY (calendar_id)`
- `exception_calendars_territory_id_fkey` · `FOREIGN KEY (territory_id) REFERENCES geo.territories(territory_id)`
  - 0..many children to 0..1 parent · [`table:geo.territories`](table-geo-territories.md)
- `exception_calendars_code_key` · `CREATE UNIQUE INDEX exception_calendars_code_key ON cards.exception_calendars USING btree (code)`
- `exception_calendars_pkey` · `CREATE UNIQUE INDEX exception_calendars_pkey ON cards.exception_calendars USING btree (calendar_id)`

## Connections

- Target of mentions (inferred) · [`routine:api.calendar_publish(text,uuid,uuid,jsonb,text)`](routine-api-calendar-publish-38a6761d2d.md)
- Target of reads (inferred) · [`routine:api.calendar_publish(text,uuid,uuid,jsonb,text)`](routine-api-calendar-publish-38a6761d2d.md), [`routine:api.calendars(uuid)`](routine-api-calendars-7aed141711.md), [`routine:cards.hours(uuid,uuid,jsonb)`](routine-cards-hours-4363f6dec7.md)
- Target of references (catalogue) · [`constraint:cards.calendar_versions.calendar_versions_calendar_id_fkey`](table-cards-calendar-versions.md)
- Target of writes (inferred) · [`routine:api.calendar_publish(text,uuid,uuid,jsonb,text)`](routine-api-calendar-publish-38a6761d2d.md)
