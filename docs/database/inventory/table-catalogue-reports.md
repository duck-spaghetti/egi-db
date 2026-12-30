# catalogue.reports

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Private receipt and target for one submission, discrepancy or adoption case.

**table** · internal · `010_moderation` → `016_visitor_contributions`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `report_id` | `uuid` | no | gen_random_uuid() | Internal report identity shared by its entries and inbox assignments. |
| `actor_id` | `uuid` | no |  | Human or registered service actor responsible for this action. |
| `request_key` | `uuid` | no |  | Caller-assigned retry identifier within the actor and target. |
| `request_digest` | `text` | no |  | Canonical input digest checked against a retried request. |
| `kind` | `text` | no |  | Intake channel or internal reason for review. |
| `catalogue_id` | `uuid` | yes |  | Destination catalogue for external and adoption reports. Null for private work. |
| `preparation_id` | `uuid` | yes |  | Private workspace for item reports. Null for catalogue reports. |
| `listing_id` | `uuid` | yes |  | Catalogue-local identity with its own selection history. |
| `listing_version` | `uuid` | yes |  | Exact listing revision identifier. |
| `binding_id` | `uuid` | yes |  | Site concerned by this report. Null for a whole listing or an unrelated report. |
| `item_id` | `uuid` | yes |  | Affected preparation item for a source change, if applicable. |
| `item_version` | `uuid` | yes |  | Immutable exact version of a source item. |
| `candidate_id` | `uuid` | yes |  | Pending adoption comparison that originated this report, if applicable. |
| `sync_version` | `uuid` | yes |  | Confirmed source batch, including individual refusal outcomes. |
| `point` | `public.geometry(Point,4326)` | yes |  | Optional WGS84 routing point. A null value selects the general inbox. |
| `revision` | `bigint` | no | 0 | Expected counter across all entries, routes and decisions. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `reports_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `reports_actor_id_request_key_key` · `UNIQUE (actor_id, request_key)`
- `reports_candidate_id_fkey` · `FOREIGN KEY (candidate_id) REFERENCES catalogue.match_candidates(candidate_id)`
  - 0..1 children to 0..1 parent · [`table:catalogue.match_candidates`](table-catalogue-match-candidates.md)
- `reports_candidate_id_key` · `UNIQUE (candidate_id)`
- `reports_catalogue_id_fkey` · `FOREIGN KEY (catalogue_id) REFERENCES catalogue.catalogues(catalogue_id)`
  - 0..many children to 0..1 parent · [`table:catalogue.catalogues`](table-catalogue-catalogues.md)
- `reports_catalogue_id_listing_id_fkey` · `FOREIGN KEY (catalogue_id, listing_id) REFERENCES catalogue.listings(catalogue_id, listing_id)`
  - 0..many children to 0..1 parent · [`table:catalogue.listings`](table-catalogue-listings.md)
- `reports_check` · `CHECK ((num_nonnulls(catalogue_id, preparation_id) = 1))`
- `reports_check1` · `CHECK (((listing_id IS NULL) = (listing_version IS NULL)))`
- `reports_item_id_fkey` · `FOREIGN KEY (item_id) REFERENCES preparation.items(item_id)`
  - 0..many children to 0..1 parent · [`table:preparation.items`](table-preparation-items.md)
- `reports_item_version_fkey` · `FOREIGN KEY (item_version) REFERENCES preparation.item_versions(item_version)`
  - 0..many children to 0..1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `reports_kind_check` · `CHECK ((kind = ANY (ARRAY['new_service'::text, 'listing'::text, 'preparation'::text, 'source_change'::text, 'sync_gap'::text, 'comparison'::text, 'general'::text])))`
- `reports_listing_id_listing_version_fkey` · `FOREIGN KEY (listing_id, listing_version) REFERENCES catalogue.listing_versions(listing_id, listing_version)`
  - 0..many children to 0..1 parent · [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md)
- `reports_pkey` · `PRIMARY KEY (report_id)`
- `reports_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES preparation.preparations(preparation_id)`
  - 0..many children to 0..1 parent · [`table:preparation.preparations`](table-preparation-preparations.md)
- `reports_sync_version_fkey` · `FOREIGN KEY (sync_version) REFERENCES preparation.sync_versions(sync_version)`
  - 0..many children to 0..1 parent · [`table:preparation.sync_versions`](table-preparation-sync-versions.md)
- `private_reports` · `CREATE INDEX private_reports ON catalogue.reports USING btree (preparation_id, item_id, created_at)`
- `report_inbox` · `CREATE INDEX report_inbox ON catalogue.reports USING btree (catalogue_id, created_at, report_id)`
- `reports_actor_id_request_key_key` · `CREATE UNIQUE INDEX reports_actor_id_request_key_key ON catalogue.reports USING btree (actor_id, request_key)`
- `reports_candidate_id_key` · `CREATE UNIQUE INDEX reports_candidate_id_key ON catalogue.reports USING btree (candidate_id)`
- `reports_pkey` · `CREATE UNIQUE INDEX reports_pkey ON catalogue.reports USING btree (report_id)`
- `support_changes` · `CREATE INDEX support_changes ON catalogue.reports USING btree (catalogue_id, listing_id, item_version) WHERE (kind = 'source_change'::text)`
- `route_report` · `CREATE TRIGGER route_report AFTER INSERT ON catalogue.reports FOR EACH ROW EXECUTE FUNCTION catalogue.route_new()`
  - [`routine:catalogue.route_new()`](routine-catalogue-route-new-ef7ea5434f.md)
- `visitor_limits` · `CREATE TRIGGER visitor_limits BEFORE INSERT ON catalogue.reports FOR EACH ROW EXECUTE FUNCTION catalogue.check_visitor_report()`
  - [`routine:catalogue.check_visitor_report()`](routine-catalogue-check-visitor-report-aaf1d54d54.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_inbox(uuid,boolean,uuid,boolean,integer,integer)`](routine-api-report-inbox-c2925d8379.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_relocate(uuid,uuid,bigint,double precision,double precision,text)`](routine-api-report-relocate-41820fbe0e.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_evidence(uuid,uuid)`](routine-api-visitor-evidence-b5805c9518.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:api.visitor_upload_begin(uuid,uuid,integer,jsonb)`](routine-api-visitor-upload-begin-273929b69d.md)
- Write · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_relocate(uuid,uuid,bigint,double precision,double precision,text)`](routine-api-report-relocate-41820fbe0e.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)

## Connections

- Target of mentions (inferred) · [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_relocate(uuid,uuid,bigint,double precision,double precision,text)`](routine-api-report-relocate-41820fbe0e.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:catalogue.report_access(uuid,uuid,boolean)`](routine-catalogue-report-access-1abb09a723.md), [`routine:catalogue.settle_comparison()`](routine-catalogue-settle-comparison-ed6f224118.md)
- Target of reads (catalogue) · [`view:catalogue.prepared_reports`](view-catalogue-prepared-reports.md)
- Target of reads (inferred) · [`routine:api.report_inbox(uuid,boolean,uuid,boolean,integer,integer)`](routine-api-report-inbox-c2925d8379.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:catalogue.check_selection(catalogue.releases,uuid)`](routine-catalogue-check-selection-3214e4f231.md), [`routine:catalogue.intake_ready(uuid,uuid)`](routine-catalogue-intake-ready-b0f2a29599.md), [`routine:catalogue.report_access(uuid,uuid,boolean)`](routine-catalogue-report-access-1abb09a723.md), [`routine:catalogue.settle_comparison()`](routine-catalogue-settle-comparison-ed6f224118.md), [`routine:catalogue.visitor_limits(uuid,text)`](routine-catalogue-visitor-limits-0e373b1c2b.md)
- Target of references (catalogue) · [`constraint:catalogue.assignments.assignments_report_id_fkey`](table-catalogue-assignments.md), [`constraint:catalogue.decisions.decisions_report_id_fkey`](table-catalogue-decisions.md), [`constraint:catalogue.entries.entries_report_id_fkey`](table-catalogue-entries.md), [`constraint:catalogue.submissions.submissions_report_id_fkey`](table-catalogue-submissions.md), [`constraint:catalogue.visitor_receipts.visitor_receipts_linked_report_fkey`](table-catalogue-visitor-receipts.md), [`constraint:catalogue.visitor_receipts.visitor_receipts_report_id_fkey`](table-catalogue-visitor-receipts.md)
- Target of writes (inferred) · [`routine:api.report_relocate(uuid,uuid,bigint,double precision,double precision,text)`](routine-api-report-relocate-41820fbe0e.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:catalogue.report_log(catalogue.reports,uuid,uuid,text,text,jsonb)`](routine-catalogue-report-log-6e2a8e7c6e.md), [`routine:catalogue.signal_candidate()`](routine-catalogue-signal-candidate-13e8db23bc.md), [`routine:catalogue.signal_change()`](routine-catalogue-signal-change-ebcaff1d78.md), [`routine:catalogue.signal_gap()`](routine-catalogue-signal-gap-af1d18cdfd.md)
