# cards.exception_intervals

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Additional or replacement civil-clock interval on an event day.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Immutable revisions preserve explicit clears, sites and evidence for older releases.

The complete body is private. Public output requires an authorized projection, field filtering and current restrictions.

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

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md)
- Write · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)

## Connections

- Target of reads (inferred) · [`routine:cards.open_state(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-open-state-54df405ddd.md), [`routine:cards.opening(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-opening-dba15b86b5.md)
- Target of writes (inferred) · [`routine:cards.hours(uuid,uuid,jsonb)`](routine-cards-hours-4363f6dec7.md)
