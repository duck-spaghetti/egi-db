# preparation.items

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Stable item and its working head. An item can precede a typed description.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `item_id` | `uuid` | no | gen_random_uuid() | Stable item identity within the preparation. Later edits change its version only. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `item_key` | `text` | no |  | Stable record key in this workspace. Preserve case and leading zeroes. |
| `kind` | `text` | no |  | Service, organization, location or untyped record. Record items cannot become ready. |
| `head` | `uuid` | no |  | Currently selected immutable revision. |
| `source_id` | `uuid` | yes |  | Registered producer for a synchronized item. Null for an item created without a producer. |
| `manual` | `boolean` | no |  | Whether an editorial change prevents automatic replacement by a source refresh. |

## Keys and rules

- `item_head` · `FOREIGN KEY (preparation_id, item_id, head) REFERENCES preparation.item_versions(preparation_id, item_id, item_version) DEFERRABLE INITIALLY DEFERRED`
  - 0..1 children to 1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `items_item_key_check` · `CHECK ((access.has_text(item_key) AND (length(item_key) <= 500)))`
- `items_kind_check` · `CHECK ((kind = ANY (ARRAY['organization'::text, 'location'::text, 'service'::text, 'record'::text])))`
- `items_pkey` · `PRIMARY KEY (item_id)`
- `items_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES preparation.preparations(preparation_id)`
  - 0..many children to 1 parent · [`table:preparation.preparations`](table-preparation-preparations.md)
- `items_preparation_id_item_id_key` · `UNIQUE (preparation_id, item_id)`
- `items_preparation_id_item_key_key` · `UNIQUE (preparation_id, item_key)`
- `items_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)`
  - 0..many children to 0..1 parent · [`table:sources.registry`](table-sources-registry.md)
- `items_pkey` · `CREATE UNIQUE INDEX items_pkey ON preparation.items USING btree (item_id)`
- `items_preparation_id_item_id_key` · `CREATE UNIQUE INDEX items_preparation_id_item_id_key ON preparation.items USING btree (preparation_id, item_id)`
- `items_preparation_id_item_key_key` · `CREATE UNIQUE INDEX items_preparation_id_item_key_key ON preparation.items USING btree (preparation_id, item_key)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_preview(uuid,uuid,integer,integer)`](routine-api-adoption-preview-504089cf2f.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.contributions(uuid,uuid,uuid,integer,integer)`](routine-api-contributions-d596488500.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.position_observe(uuid,uuid,uuid,double precision,double precision,text,text,numeric)`](routine-api-position-observe-8bedb523e8.md), [`routine:api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)`](routine-api-position-request-5705967ce8.md), [`routine:api.position_review(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-position-review-d346eb7c72.md), [`routine:api.preparation_read(uuid,uuid,integer,integer)`](routine-api-preparation-read-a4d542bdbc.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_recovery_preview(uuid,uuid,uuid,text[])`](routine-api-preparation-recovery-preview-d8ad69ca05.md), [`routine:api.preparation_relate(uuid,uuid,uuid,text,bigint,text)`](routine-api-preparation-relate-48ec87c0e7.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.sync_stage(uuid,uuid,jsonb)`](routine-api-sync-stage-9beab0fda4.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:api.withdrawal_status(uuid,uuid,text[])`](routine-api-withdrawal-status-af1901b63f.md)
- Write · [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)

## Connections

- Target of mentions (inferred) · [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
- Target of reads (inferred) · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.contributions(uuid,uuid,uuid,integer,integer)`](routine-api-contributions-d596488500.md), [`routine:api.preparation_read(uuid,uuid,integer,integer)`](routine-api-preparation-read-a4d542bdbc.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_recovery_preview(uuid,uuid,uuid,text[])`](routine-api-preparation-recovery-preview-d8ad69ca05.md), [`routine:api.preparation_relate(uuid,uuid,uuid,text,bigint,text)`](routine-api-preparation-relate-48ec87c0e7.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.sync_stage(uuid,uuid,jsonb)`](routine-api-sync-stage-9beab0fda4.md), [`routine:api.withdrawal_status(uuid,uuid,text[])`](routine-api-withdrawal-status-af1901b63f.md), [`routine:catalogue."position"(jsonb,uuid,uuid,uuid,uuid,uuid)`](routine-catalogue-position-acc0ec283d.md), [`routine:catalogue.attribution(jsonb,uuid)`](routine-catalogue-attribution-7deb47a5ae.md), [`routine:catalogue.check_machine(catalogue.adoptions,uuid,text)`](routine-catalogue-check-machine-cee818641b.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md), [`routine:catalogue.review_inputs(catalogue.adoptions,uuid,boolean,jsonb)`](routine-catalogue-review-inputs-1dcc34280d.md), [`routine:catalogue.signal_gap()`](routine-catalogue-signal-gap-af1d18cdfd.md), [`routine:geo.current_target(text,uuid,uuid,uuid,uuid,uuid,boolean)`](routine-geo-current-target-7f48b1b633.md), [`routine:preparation."freeze"(uuid,uuid,text,uuid[])`](routine-preparation-freeze-5dc6572950.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
- Target of references (catalogue) · [`constraint:catalogue.exclusions.exclusions_item_id_fkey`](table-catalogue-exclusions.md), [`constraint:catalogue.listings.listings_anchor_fkey`](table-catalogue-listings.md), [`constraint:catalogue.match_candidates.match_candidates_left_item_fkey`](table-catalogue-match-candidates.md), [`constraint:catalogue.match_candidates.match_candidates_right_item_fkey`](table-catalogue-match-candidates.md), [`constraint:catalogue.offer_assignments.offer_assignments_item_id_fkey`](table-catalogue-offer-assignments.md), [`constraint:catalogue.reports.reports_item_id_fkey`](table-catalogue-reports.md), [`constraint:catalogue.resolution_members.resolution_members_item_id_fkey`](table-catalogue-resolution-members.md), [`constraint:preparation.item_versions.item_versions_preparation_id_item_id_fkey`](table-preparation-item-versions.md), [`constraint:preparation.subject_links.subject_links_preparation_id_left_item_fkey`](table-preparation-subject-links.md), [`constraint:preparation.subject_links.subject_links_preparation_id_right_item_fkey`](table-preparation-subject-links.md)
- Target of writes (inferred) · [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
