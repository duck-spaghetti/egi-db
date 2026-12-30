# cards.calendar_event_versions

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Exact advisory or confirmed event and inclusive dates.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Immutable revisions preserve explicit clears, sites and evidence for older releases.

The complete body is private. Public output requires an authorized projection, field filtering and current restrictions.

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

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.calendars(uuid)`](routine-api-calendars-7aed141711.md), [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)
- Write · [`routine:api.calendar_publish(text,uuid,uuid,jsonb,text)`](routine-api-calendar-publish-38a6761d2d.md)

## Connections

- Target of reads (inferred) · [`routine:api.calendars(uuid)`](routine-api-calendars-7aed141711.md), [`routine:cards.hours(uuid,uuid,jsonb)`](routine-cards-hours-4363f6dec7.md), [`routine:cards.open_state(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-open-state-54df405ddd.md)
- Target of references (catalogue) · [`constraint:cards.schedule_exception_effects.schedule_exception_effects_version_id_event_id_fkey`](table-cards-schedule-exception-effects.md)
- Target of writes (inferred) · [`routine:api.calendar_publish(text,uuid,uuid,jsonb,text)`](routine-api-calendar-publish-38a6761d2d.md)
