# preparation.item_versions

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

One immutable work version, with a private draft or exact typed revision.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `item_version` | `uuid` | no | gen_random_uuid() | Immutable exact version of a source item. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `item_id` | `uuid` | no |  | Stable identity of the related preparation item. |
| `prior` | `uuid` | yes |  | Preceding version, absent for a new identity. |
| `revision_id` | `uuid` | yes |  | Identifier of an exact immutable revision. |
| `state` | `text` | no |  | Review state at this exact item version. |
| `draft` | `jsonb` | yes |  | Private incomplete body. Null when a typed revision is present. |
| `actor_id` | `uuid` | no |  | Editor or importer responsible for this exact input version. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `origin` | `text` | no |  | Operation that produced this version. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `item_versions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `item_versions_check` · `CHECK (((revision_id IS NULL) = (draft IS NOT NULL)))`
- `item_versions_check1` · `CHECK (((state <> 'ready'::text) OR (revision_id IS NOT NULL)))`
- `item_versions_draft_check` · `CHECK (((draft IS NULL) OR ((jsonb_typeof(draft) = 'object'::text) AND (octet_length((draft)::text) <= 2097152))))`
- `item_versions_origin_check` · `CHECK ((origin = ANY (ARRAY['editor'::text, 'sync'::text, 'recovery'::text, 'proposal'::text, 'intake'::text, 'geography'::text])))`
- `item_versions_pkey` · `PRIMARY KEY (item_version)`
- `item_versions_preparation_id_item_id_fkey` · `FOREIGN KEY (preparation_id, item_id) REFERENCES preparation.items(preparation_id, item_id)`
  - 0..many children to 1 parent · [`table:preparation.items`](table-preparation-items.md)
- `item_versions_preparation_id_item_id_item_version_key` · `UNIQUE (preparation_id, item_id, item_version)`
- `item_versions_preparation_id_item_id_prior_fkey` · `FOREIGN KEY (preparation_id, item_id, prior) REFERENCES preparation.item_versions(preparation_id, item_id, item_version)`
  - 0..many children to 0..1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `item_versions_reason_check` · `CHECK (access.has_text(reason))`
- `item_versions_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES cards.entity_revisions(revision_id)`
  - 0..1 children to 0..1 parent · [`table:cards.entity_revisions`](table-cards-entity-revisions.md)
- `item_versions_revision_id_key` · `UNIQUE (revision_id)`
- `item_versions_state_check` · `CHECK ((state = ANY (ARRAY['partial'::text, 'ready'::text, 'held'::text, 'suspended'::text, 'trash'::text])))`
- `item_chronology` · `CREATE INDEX item_chronology ON preparation.item_versions USING btree (item_id, created_at DESC, item_version)`
- `item_versions_pkey` · `CREATE UNIQUE INDEX item_versions_pkey ON preparation.item_versions USING btree (item_version)`
- `item_versions_preparation_id_item_id_item_version_key` · `CREATE UNIQUE INDEX item_versions_preparation_id_item_id_item_version_key ON preparation.item_versions USING btree (preparation_id, item_id, item_version)`
- `item_versions_revision_id_key` · `CREATE UNIQUE INDEX item_versions_revision_id_key ON preparation.item_versions USING btree (revision_id)`
- `changed_support` · `CREATE TRIGGER changed_support AFTER INSERT ON preparation.item_versions FOR EACH ROW WHEN ((new.prior IS NOT NULL)) EXECUTE FUNCTION catalogue.signal_change()`
  - [`routine:catalogue.signal_change()`](routine-catalogue-signal-change-ebcaff1d78.md)
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON preparation.item_versions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.position_observe(uuid,uuid,uuid,double precision,double precision,text,text,numeric)`](routine-api-position-observe-8bedb523e8.md), [`routine:api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)`](routine-api-position-request-5705967ce8.md), [`routine:api.position_review(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-position-review-d346eb7c72.md), [`routine:api.preparation_compare(uuid,uuid,uuid)`](routine-api-preparation-compare-d065781271.md), [`routine:api.preparation_history(uuid,uuid,integer,integer)`](routine-api-preparation-history-32fbdcbc17.md), [`routine:api.preparation_read(uuid,uuid,integer,integer)`](routine-api-preparation-read-a4d542bdbc.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_recovery_preview(uuid,uuid,uuid,text[])`](routine-api-preparation-recovery-preview-d8ad69ca05.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.sync_stage(uuid,uuid,jsonb)`](routine-api-sync-stage-9beab0fda4.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:api.withdraw_listing(uuid,uuid,uuid,text)`](routine-api-withdraw-listing-a4955ce5e8.md)
- Write · [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)

## Connections

- Target of mentions (inferred) · [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md)
- Target of reads (catalogue) · [`view:catalogue.shared_entities`](view-catalogue-shared-entities.md)
- Target of reads (inferred) · [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.preparation_compare(uuid,uuid,uuid)`](routine-api-preparation-compare-d065781271.md), [`routine:api.preparation_history(uuid,uuid,integer,integer)`](routine-api-preparation-history-32fbdcbc17.md), [`routine:api.preparation_read(uuid,uuid,integer,integer)`](routine-api-preparation-read-a4d542bdbc.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_recovery_preview(uuid,uuid,uuid,text[])`](routine-api-preparation-recovery-preview-d8ad69ca05.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_stage(uuid,uuid,jsonb)`](routine-api-sync-stage-9beab0fda4.md), [`routine:cards.decide(uuid,uuid,uuid,text,jsonb,uuid[],uuid,text[])`](routine-cards-decide-fdfd12113e.md), [`routine:catalogue.advance_simple(catalogue.adoptions,uuid,text)`](routine-catalogue-advance-simple-f0e2d2cc38.md), [`routine:catalogue.attribution(jsonb,uuid)`](routine-catalogue-attribution-7deb47a5ae.md), [`routine:catalogue.check_machine(catalogue.adoptions,uuid,text)`](routine-catalogue-check-machine-cee818641b.md), [`routine:catalogue.check_visitor_release()`](routine-catalogue-check-visitor-release-98e5c40a5c.md), [`routine:catalogue.corrected(uuid,uuid,uuid,jsonb,jsonb,uuid[],text)`](routine-catalogue-corrected-fec44733b7.md), [`routine:catalogue.install_group(uuid,uuid,uuid,uuid,uuid[],uuid[],text)`](routine-catalogue-install-group-1f2b69d619.md), [`routine:catalogue.intake_ready(uuid,uuid)`](routine-catalogue-intake-ready-b0f2a29599.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md), [`routine:catalogue.proposed(uuid)`](routine-catalogue-proposed-039e4d4933.md), [`routine:catalogue.release_origins(uuid)`](routine-catalogue-release-origins-78af6e0918.md), [`routine:catalogue.signal_gap()`](routine-catalogue-signal-gap-af1d18cdfd.md), [`routine:geo.current_target(text,uuid,uuid,uuid,uuid,uuid,boolean)`](routine-geo-current-target-7f48b1b633.md), [`routine:hsds.graph(jsonb)`](routine-hsds-graph-f640ecc1dd.md), [`routine:preparation."freeze"(uuid,uuid,text,uuid[])`](routine-preparation-freeze-5dc6572950.md), [`routine:preparation.body(uuid)`](routine-preparation-body-06dcf5dcb1.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
- Target of references (catalogue) · [`constraint:cards.value_evidence.value_evidence_item_version_fkey`](table-cards-value-evidence.md), [`constraint:catalogue.corrections.corrections_item_version_fkey`](table-catalogue-corrections.md), [`constraint:catalogue.entries.entries_accepted_version_fkey`](table-catalogue-entries.md), [`constraint:catalogue.match_candidates.match_candidates_left_version_fkey`](table-catalogue-match-candidates.md), [`constraint:catalogue.match_candidates.match_candidates_right_version_fkey`](table-catalogue-match-candidates.md), [`constraint:catalogue.reports.reports_item_version_fkey`](table-catalogue-reports.md), [`constraint:catalogue.resolution_members.resolution_members_item_version_fkey`](table-catalogue-resolution-members.md), [`constraint:catalogue.support.support_preparation_id_item_id_item_version_fkey`](table-catalogue-support.md), [`constraint:preparation.item_versions.item_versions_preparation_id_item_id_prior_fkey`](table-preparation-item-versions.md), [`constraint:preparation.items.item_head`](table-preparation-items.md), [`constraint:preparation.members.members_preparation_id_item_id_item_version_fkey`](table-preparation-members.md), [`constraint:preparation.proposals.proposals_selected_version_fkey`](table-preparation-proposals.md), [`constraint:preparation.recovery_origins.recovery_origins_item_version_fkey`](table-preparation-recovery-origins.md), [`constraint:preparation.recovery_origins.recovery_origins_origin_fkey`](table-preparation-recovery-origins.md), [`constraint:preparation.recovery_previews.recovery_previews_preparation_id_item_id_item_version_fkey`](table-preparation-recovery-previews.md), [`constraint:preparation.recovery_previews.recovery_previews_preparation_id_item_id_origin_fkey`](table-preparation-recovery-previews.md), [`constraint:preparation.recovery_previews.recovery_previews_result_fkey`](table-preparation-recovery-previews.md), [`constraint:preparation.sync_entries.sync_entries_item_version_fkey`](table-preparation-sync-entries.md)
- Target of writes (inferred) · [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
