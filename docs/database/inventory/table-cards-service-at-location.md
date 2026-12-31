# cards.service_at_location

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Versioned site relationship and override keys. No primary site is implied.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Immutable revisions preserve explicit clears, sites and evidence for older releases.

The complete body is private. Public output requires an authorized projection, field filtering and current restrictions.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `binding_id` | `uuid` | no |  | Stable site identifier within one service, independent of the chosen location revision. |
| `binding_version` | `uuid` | no |  | Exact binding and overrides, preserved across unrelated service edits. |
| `ordinal` | `integer` | no |  | One-based position in the ordered collection. |
| `location_revision` | `uuid` | no |  | Pinned location revision supplying the site. |
| `label` | `text` | yes |  | Human-readable label as supplied. |
| `specific` | `jsonb` | no |  | Explicit site replacements. Empty arrays clear and missing keys inherit. |

## Keys and rules

- `service_at_location_location_revision_fkey` · `FOREIGN KEY (location_revision) REFERENCES cards.location_revisions(revision_id)`
  - 0..many children to 1 parent · [`table:cards.location_revisions`](table-cards-location-revisions.md)
- `service_at_location_ordinal_check` · `CHECK (((ordinal >= 1) AND (ordinal <= 200)))`
- `service_at_location_pkey` · `PRIMARY KEY (revision_id, binding_id)`
- `service_at_location_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES cards.service_revisions(revision_id)`
  - 0..many children to 1 parent · [`table:cards.service_revisions`](table-cards-service-revisions.md)
- `service_at_location_revision_id_ordinal_key` · `UNIQUE (revision_id, ordinal)`
- `service_at_location_specific_check` · `CHECK (((jsonb_typeof(specific) = 'object'::text) AND (octet_length((specific)::text) <= 131072)))`
- `location_consumers` · `CREATE INDEX location_consumers ON cards.service_at_location USING btree (location_revision, revision_id)`
- `service_at_location_pkey` · `CREATE UNIQUE INDEX service_at_location_pkey ON cards.service_at_location USING btree (revision_id, binding_id)`
- `service_at_location_revision_id_ordinal_key` · `CREATE UNIQUE INDEX service_at_location_revision_id_ordinal_key ON cards.service_at_location USING btree (revision_id, ordinal)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.contact_protect(uuid,uuid,uuid,uuid,bigint,text)`](routine-api-contact-protect-b80f4e4d2d.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.position_impacts(uuid,uuid)`](routine-api-position-impacts-962975381f.md), [`routine:api.position_observe(uuid,uuid,uuid,double precision,double precision,text,text,numeric)`](routine-api-position-observe-8bedb523e8.md), [`routine:api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)`](routine-api-position-request-5705967ce8.md), [`routine:api.position_review(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-position-review-d346eb7c72.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)
- Write · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)

## Connections

- Target of reads (catalogue) · [`view:catalogue.shared_entities`](view-catalogue-shared-entities.md)
- Target of reads (inferred) · [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.position_impacts(uuid,uuid)`](routine-api-position-impacts-962975381f.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:cards.closure(uuid)`](routine-cards-closure-b1d343c260.md), [`routine:cards.eligible(uuid)`](routine-cards-eligible-3fa6831200.md), [`routine:cards.save_locations(uuid,uuid,uuid,text,uuid,jsonb)`](routine-cards-save-locations-b5381f87d9.md), [`routine:cards.schedule_set(uuid,uuid,text,uuid)`](routine-cards-schedule-set-9102281b0a.md), [`routine:catalogue.check_selection(catalogue.releases,uuid)`](routine-catalogue-check-selection-3214e4f231.md), [`routine:catalogue.compare(uuid,jsonb)`](routine-catalogue-compare-01ee8a08ae.md), [`routine:catalogue.contacts(jsonb,uuid,uuid,uuid,boolean)`](routine-catalogue-contacts-1bd7eba4db.md), [`routine:catalogue.matching(jsonb,uuid,uuid,uuid,jsonb)`](routine-catalogue-matching-bacb72be6f.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md), [`routine:catalogue.places(jsonb,uuid,uuid,boolean)`](routine-catalogue-places-f78287aa35.md), [`routine:geo.current_target(text,uuid,uuid,uuid,uuid,uuid,boolean)`](routine-geo-current-target-7f48b1b633.md), [`routine:hsds.graph(jsonb)`](routine-hsds-graph-f640ecc1dd.md)
- Target of references (catalogue) · [`constraint:cards.components.components_revision_id_binding_id_fkey`](table-cards-components.md)
- Target of writes (inferred) · [`routine:cards.save_locations(uuid,uuid,uuid,text,uuid,jsonb)`](routine-cards-save-locations-b5381f87d9.md)
