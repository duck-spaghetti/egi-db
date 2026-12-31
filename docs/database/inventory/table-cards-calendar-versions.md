# cards.calendar_versions

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

One complete approved calendar publication.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Immutable revisions preserve explicit clears, sites and evidence for older releases.

The complete body is private. Public output requires an authorized projection, field filtering and current restrictions.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `version_id` | `uuid` | no | gen_random_uuid() | Exact frozen edition of the exception calendar. |
| `calendar_id` | `uuid` | no |  | Stable exception calendar identity. |
| `actor_id` | `uuid` | no |  | Human or registered service actor responsible for this action. |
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

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.calendars(uuid)`](routine-api-calendars-7aed141711.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)
- Write · [`routine:api.calendar_publish(text,uuid,uuid,jsonb,text)`](routine-api-calendar-publish-38a6761d2d.md)

## Connections

- Target of reads (inferred) · [`routine:api.calendars(uuid)`](routine-api-calendars-7aed141711.md), [`routine:cards.hours(uuid,uuid,jsonb)`](routine-cards-hours-4363f6dec7.md)
- Target of references (catalogue) · [`constraint:cards.calendar_event_versions.calendar_event_versions_version_id_fkey`](table-cards-calendar-event-versions.md), [`constraint:cards.exception_calendars.active_calendar`](table-cards-exception-calendars.md), [`constraint:cards.schedule_calendar_links.schedule_calendar_links_calendar_id_version_id_fkey`](table-cards-schedule-calendar-links.md)
- Target of writes (inferred) · [`routine:api.calendar_publish(text,uuid,uuid,jsonb,text)`](routine-api-calendar-publish-38a6761d2d.md)
