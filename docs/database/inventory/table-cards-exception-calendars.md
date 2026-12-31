# cards.exception_calendars

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Shared calendar, optionally bounded to one territory.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Immutable revisions preserve explicit clears, sites and evidence for older releases.

The complete body is private. Public output requires an authorized projection, field filtering and current restrictions.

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

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.calendar_publish(text,uuid,uuid,jsonb,text)`](routine-api-calendar-publish-38a6761d2d.md), [`routine:api.calendars(uuid)`](routine-api-calendars-7aed141711.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)
- Write · [`routine:api.calendar_publish(text,uuid,uuid,jsonb,text)`](routine-api-calendar-publish-38a6761d2d.md)

## Connections

- Target of mentions (inferred) · [`routine:api.calendar_publish(text,uuid,uuid,jsonb,text)`](routine-api-calendar-publish-38a6761d2d.md)
- Target of reads (inferred) · [`routine:api.calendar_publish(text,uuid,uuid,jsonb,text)`](routine-api-calendar-publish-38a6761d2d.md), [`routine:api.calendars(uuid)`](routine-api-calendars-7aed141711.md), [`routine:cards.hours(uuid,uuid,jsonb)`](routine-cards-hours-4363f6dec7.md)
- Target of references (catalogue) · [`constraint:cards.calendar_versions.calendar_versions_calendar_id_fkey`](table-cards-calendar-versions.md)
- Target of writes (inferred) · [`routine:api.calendar_publish(text,uuid,uuid,jsonb,text)`](routine-api-calendar-publish-38a6761d2d.md)
