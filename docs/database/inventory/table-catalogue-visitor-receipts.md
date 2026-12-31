# catalogue.visitor_receipts

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Private capability and linked moderation outcome for an anonymous report.

**table** · internal · `016_visitor_contributions`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Codes expire 90 days after final closure and are invalidated during recovery.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `report_id` | `uuid` | no |  | Root report that owns the tracking receipt and attachment decisions. |
| `code_hash` | `text` | yes |  | Second digest of the random capability, removed on expiry or restore. |
| `fingerprint` | `text` | no |  | Digest binding the submitted form, code digest, scope and ordered files to a retry. |
| `closed_at` | `timestamp with time zone` | yes |  | Final entry closure across both reports, cleared on reopening. |
| `linked_report` | `uuid` | yes |  | Single downstream report selected by moderation. |
| `route_key` | `uuid` | yes |  | Stable request ID for replaying a routing action. |
| `route_digest` | `text` | yes |  | Fingerprint of the chosen target and moderation reason. |

## Keys and rules

- `visitor_receipts_check` · `CHECK ((report_id IS DISTINCT FROM linked_report))`
- `visitor_receipts_code_hash_key` · `UNIQUE (code_hash)`
- `visitor_receipts_linked_report_fkey` · `FOREIGN KEY (linked_report) REFERENCES catalogue.reports(report_id)`
  - 0..1 children to 0..1 parent · [`table:catalogue.reports`](table-catalogue-reports.md)
- `visitor_receipts_linked_report_key` · `UNIQUE (linked_report)`
- `visitor_receipts_pkey` · `PRIMARY KEY (report_id)`
- `visitor_receipts_report_id_fkey` · `FOREIGN KEY (report_id) REFERENCES catalogue.reports(report_id)`
  - 0..1 children to 1 parent · [`table:catalogue.reports`](table-catalogue-reports.md)
- `visitor_code_expiry` · `CREATE INDEX visitor_code_expiry ON catalogue.visitor_receipts USING btree (closed_at) WHERE (code_hash IS NOT NULL)`
- `visitor_receipts_code_hash_key` · `CREATE UNIQUE INDEX visitor_receipts_code_hash_key ON catalogue.visitor_receipts USING btree (code_hash)`
- `visitor_receipts_linked_report_key` · `CREATE UNIQUE INDEX visitor_receipts_linked_report_key ON catalogue.visitor_receipts USING btree (linked_report)`
- `visitor_receipts_pkey` · `CREATE UNIQUE INDEX visitor_receipts_pkey ON catalogue.visitor_receipts USING btree (report_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_cleanup(integer,boolean)`](routine-api-visitor-cleanup-9af357da41.md), [`routine:api.visitor_evidence(uuid,uuid)`](routine-api-visitor-evidence-b5805c9518.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_status(text)`](routine-api-visitor-status-6c6c65a71e.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)
- Write · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_cleanup(integer,boolean)`](routine-api-visitor-cleanup-9af357da41.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)

## Connections

- Target of mentions (inferred) · [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_status(text)`](routine-api-visitor-status-6c6c65a71e.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:catalogue.visitor_closed()`](routine-catalogue-visitor-closed-d3ab9f3139.md)
- Target of reads (inferred) · [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_cleanup(integer,boolean)`](routine-api-visitor-cleanup-9af357da41.md), [`routine:api.visitor_evidence(uuid,uuid)`](routine-api-visitor-evidence-b5805c9518.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_status(text)`](routine-api-visitor-status-6c6c65a71e.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:catalogue.visitor_closed()`](routine-catalogue-visitor-closed-d3ab9f3139.md)
- Target of references (catalogue) · [`constraint:sources.visitor_uploads.visitor_uploads_report_id_fkey`](table-sources-visitor-uploads.md)
- Target of writes (inferred) · [`routine:api.visitor_cleanup(integer,boolean)`](routine-api-visitor-cleanup-9af357da41.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:catalogue.isolate_visitor_restore()`](routine-catalogue-isolate-visitor-restore-e6fe62bf0a.md), [`routine:catalogue.visitor_closed()`](routine-catalogue-visitor-closed-d3ab9f3139.md)
