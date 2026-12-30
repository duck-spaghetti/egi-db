# catalogue.entries

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

One proposed change and its review status. Raw entries never become public fields.

**table** · internal · `010_moderation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `entry_id` | `uuid` | no | gen_random_uuid() | One independently reviewable entry in a report. |
| `report_id` | `uuid` | no |  | Parent report controlling this entry and its decision history. |
| `ordinal` | `integer` | no |  | One-based position in the ordered collection. |
| `body` | `jsonb` | no |  | Original validated request for exact replay comparison. |
| `state` | `text` | no | 'open'::text | Current review state, independent of publication. |
| `accepted_version` | `uuid` | yes |  | Exact reviewed new service, null before acceptance or after reopening. |

## Keys and rules

- `entries_accepted_version_fkey` · `FOREIGN KEY (accepted_version) REFERENCES preparation.item_versions(item_version)`
  - 0..many children to 0..1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `entries_body_check` · `CHECK (((jsonb_typeof(body) = 'object'::text) AND (octet_length((body)::text) <= 131072)))`
- `entries_ordinal_check` · `CHECK ((ordinal > 0))`
- `entries_pkey` · `PRIMARY KEY (entry_id)`
- `entries_report_id_fkey` · `FOREIGN KEY (report_id) REFERENCES catalogue.reports(report_id)`
  - 0..many children to 1 parent · [`table:catalogue.reports`](table-catalogue-reports.md)
- `entries_report_id_ordinal_key` · `UNIQUE (report_id, ordinal)`
- `entries_state_check` · `CHECK ((state = ANY (ARRAY['open'::text, 'deferred'::text, 'dismissed'::text, 'accepted'::text, 'resolved'::text])))`
- `entries_pkey` · `CREATE UNIQUE INDEX entries_pkey ON catalogue.entries USING btree (entry_id)`
- `entries_report_id_ordinal_key` · `CREATE UNIQUE INDEX entries_report_id_ordinal_key ON catalogue.entries USING btree (report_id, ordinal)`
- `review_by_version` · `CREATE INDEX review_by_version ON catalogue.entries USING btree (accepted_version) WHERE (accepted_version IS NOT NULL)`
- `visitor_closure` · `CREATE TRIGGER visitor_closure AFTER UPDATE OF state ON catalogue.entries FOR EACH ROW EXECUTE FUNCTION catalogue.visitor_closed()`
  - [`routine:catalogue.visitor_closed()`](routine-catalogue-visitor-closed-d3ab9f3139.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_inbox(uuid,boolean,uuid,boolean,integer,integer)`](routine-api-report-inbox-c2925d8379.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_status(text)`](routine-api-visitor-status-6c6c65a71e.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)
- Write · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)

## Connections

- Target of mentions (inferred) · [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:catalogue.settle_comparison()`](routine-catalogue-settle-comparison-ed6f224118.md)
- Target of reads (catalogue) · [`view:catalogue.prepared_reports`](view-catalogue-prepared-reports.md)
- Target of reads (inferred) · [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_inbox(uuid,boolean,uuid,boolean,integer,integer)`](routine-api-report-inbox-c2925d8379.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_status(text)`](routine-api-visitor-status-6c6c65a71e.md), [`routine:catalogue.check_selection(catalogue.releases,uuid)`](routine-catalogue-check-selection-3214e4f231.md), [`routine:catalogue.intake_ready(uuid,uuid)`](routine-catalogue-intake-ready-b0f2a29599.md), [`routine:catalogue.settle_comparison()`](routine-catalogue-settle-comparison-ed6f224118.md), [`routine:catalogue.visitor_closed()`](routine-catalogue-visitor-closed-d3ab9f3139.md)
- Target of references (catalogue) · [`constraint:catalogue.decisions.decisions_entry_id_fkey`](table-catalogue-decisions.md)
- Target of writes (inferred) · [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:catalogue.settle_comparison()`](routine-catalogue-settle-comparison-ed6f224118.md), [`routine:catalogue.signal_candidate()`](routine-catalogue-signal-candidate-13e8db23bc.md), [`routine:catalogue.signal_change()`](routine-catalogue-signal-change-ebcaff1d78.md), [`routine:catalogue.signal_gap()`](routine-catalogue-signal-gap-af1d18cdfd.md)
