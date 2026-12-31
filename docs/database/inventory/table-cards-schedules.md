# cards.schedules

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Local-clock rule for a service, intake, facility, organization or contact.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Immutable revisions preserve explicit clears, sites and evidence for older releases.

The complete body is private. Public output requires an authorized projection, field filtering and current restrictions.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `component_id` | `uuid` | no |  | Stable component identifier within a revision. |
| `scope` | `text` | no |  | Service, intake, organization, location or specific contact. |
| `contact_id` | `uuid` | yes |  | Contact component in this revision. Null for non-contact hours. |
| `timezone` | `text` | no |  | IANA time zone for civil-clock evaluation. |
| `completeness` | `text` | no |  | Whether absence may imply closure instead of an unknown schedule. |
| `valid_from` | `date` | yes |  | Inclusive first effective date. Null for an open start. |
| `valid_to` | `date` | yes |  | Exclusive upper date. Null for an open end. |
| `appointment` | `boolean` | no |  | Whether the provider declares that an appointment is required. |

## Keys and rules

- `schedules_check` · `CHECK (((scope = 'contact'::text) = (contact_id IS NOT NULL)))`
- `schedules_check1` · `CHECK (((valid_to IS NULL) OR (valid_from IS NULL) OR (valid_from < valid_to)))`
- `schedules_completeness_check` · `CHECK ((completeness = ANY (ARRAY['complete'::text, 'partial'::text, 'unknown'::text])))`
- `schedules_pkey` · `PRIMARY KEY (revision_id, component_id)`
- `schedules_revision_id_component_id_fkey` · `FOREIGN KEY (revision_id, component_id) REFERENCES cards.components(revision_id, component_id)`
  - 0..1 children to 1 parent · [`table:cards.components`](table-cards-components.md)
- `schedules_revision_id_contact_id_fkey` · `FOREIGN KEY (revision_id, contact_id) REFERENCES cards.contact_entries(revision_id, component_id)`
  - 0..many children to 0..1 parent · [`table:cards.contact_entries`](table-cards-contact-entries.md)
- `schedules_scope_check` · `CHECK ((scope = ANY (ARRAY['service'::text, 'organization'::text, 'location'::text, 'intake'::text, 'contact'::text])))`
- `schedules_pkey` · `CREATE UNIQUE INDEX schedules_pkey ON cards.schedules USING btree (revision_id, component_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md)
- Write · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)

## Connections

- Target of mentions (inferred) · [`routine:cards.open_state(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-open-state-54df405ddd.md)
- Target of reads (inferred) · [`routine:cards.schedule_set(uuid,uuid,text,uuid)`](routine-cards-schedule-set-9102281b0a.md), [`routine:catalogue.weekly(uuid,uuid,jsonb)`](routine-catalogue-weekly-9d13a0a893.md)
- Target of references (catalogue) · [`constraint:cards.schedule_calendar_links.schedule_calendar_links_revision_id_schedule_id_fkey`](table-cards-schedule-calendar-links.md), [`constraint:cards.schedule_days.schedule_days_revision_id_schedule_id_fkey`](table-cards-schedule-days.md)
- Target of writes (inferred) · [`routine:cards.hours(uuid,uuid,jsonb)`](routine-cards-hours-4363f6dec7.md)
