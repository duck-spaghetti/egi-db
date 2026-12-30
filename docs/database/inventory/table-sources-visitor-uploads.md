# sources.visitor_uploads

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-sources.md)

Quarantine receipts and lifecycle for individual files before and after editorial review.

**table** · internal · `016_visitor_contributions`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Abandoned requests expire after 24 hours. Non-admitted uploads expire 30 days after closure. Admitted evidence follows source policy.

Treat receipts, paths, original bytes and independent registry data as private. Check the exact source grant.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `upload_id` | `uuid` | no | gen_random_uuid() | Random identifier used to construct the reserved object key. |
| `catalogue_id` | `uuid` | no |  | Catalogue owning this private intake workflow. |
| `writer` | `uuid` | no |  | Registered operator who committed the pre-upload intent. |
| `request_key` | `uuid` | no |  | Request UUID shared with one subsequent submission. |
| `slot` | `integer` | no |  | Stable one-based position within the upload request. |
| `file_info` | `jsonb` | yes |  | Expected digest, size and MIME type, cleared on confirmed disposal. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Start of the upload reservation and abandoned file deadline. |
| `origin_xid` | `xid8` | no | pg_current_xact_id() | Reject completion in the transaction which created the intent. |
| `state` | `text` | no | 'pending'::text | Quarantine, scan, admission or disposal state. |
| `descriptor` | `jsonb` | yes |  | Private verified storage location, never supplied by a visitor. |
| `report_id` | `uuid` | yes |  | Root report that owns the tracking receipt and attachment decisions. |
| `acquisition_id` | `uuid` | yes |  | Permanent acquisition created by an individual admission. |
| `admission_digest` | `text` | yes |  | Fingerprint of the admission flags and reason for replay. |
| `disposal_digest` | `text` | yes |  | Fingerprint of the verified deletion receipt. |

## Keys and rules

- `visitor_uploads_acquisition_id_fkey` · `FOREIGN KEY (acquisition_id) REFERENCES sources.acquisitions(acquisition_id)`
  - 0..1 children to 0..1 parent · [`table:sources.acquisitions`](table-sources-acquisitions.md)
- `visitor_uploads_acquisition_id_key` · `UNIQUE (acquisition_id)`
- `visitor_uploads_catalogue_id_fkey` · `FOREIGN KEY (catalogue_id) REFERENCES catalogue.visitor_settings(catalogue_id)`
  - 0..many children to 1 parent · [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md)
- `visitor_uploads_catalogue_id_request_key_slot_key` · `UNIQUE (catalogue_id, request_key, slot)`
- `visitor_uploads_check` · `CHECK (((state = 'admitted'::text) = (acquisition_id IS NOT NULL)))`
- `visitor_uploads_pkey` · `PRIMARY KEY (upload_id)`
- `visitor_uploads_report_id_fkey` · `FOREIGN KEY (report_id) REFERENCES catalogue.visitor_receipts(report_id)`
  - 0..many children to 0..1 parent · [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md)
- `visitor_uploads_slot_check` · `CHECK (((slot >= 1) AND (slot <= 5)))`
- `visitor_uploads_state_check` · `CHECK ((state = ANY (ARRAY['pending'::text, 'clean'::text, 'rejected'::text, 'admitted'::text, 'disposal'::text, 'disposed'::text, 'quarantined'::text])))`
- `visitor_uploads_writer_fkey` · `FOREIGN KEY (writer) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `visitor_acquisitions` · `CREATE UNIQUE INDEX visitor_acquisitions ON sources.visitor_uploads USING btree (acquisition_id) WHERE (state = 'admitted'::text)`
- `visitor_disposals` · `CREATE INDEX visitor_disposals ON sources.visitor_uploads USING btree (writer, created_at) WHERE (state = 'disposal'::text)`
- `visitor_expiry` · `CREATE INDEX visitor_expiry ON sources.visitor_uploads USING btree (created_at) WHERE (state = ANY (ARRAY['pending'::text, 'clean'::text, 'rejected'::text]))`
- `visitor_files` · `CREATE INDEX visitor_files ON sources.visitor_uploads USING btree (report_id)`
- `visitor_upload_rate` · `CREATE INDEX visitor_upload_rate ON sources.visitor_uploads USING btree (catalogue_id, created_at)`
- `visitor_uploads_acquisition_id_key` · `CREATE UNIQUE INDEX visitor_uploads_acquisition_id_key ON sources.visitor_uploads USING btree (acquisition_id)`
- `visitor_uploads_catalogue_id_request_key_slot_key` · `CREATE UNIQUE INDEX visitor_uploads_catalogue_id_request_key_slot_key ON sources.visitor_uploads USING btree (catalogue_id, request_key, slot)`
- `visitor_uploads_pkey` · `CREATE UNIQUE INDEX visitor_uploads_pkey ON sources.visitor_uploads USING btree (upload_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_relocate(uuid,uuid,bigint,double precision,double precision,text)`](routine-api-report-relocate-41820fbe0e.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_cleanup(integer,boolean)`](routine-api-visitor-cleanup-9af357da41.md), [`routine:api.visitor_disposal(integer)`](routine-api-visitor-disposal-32623208db.md), [`routine:api.visitor_disposed(uuid,jsonb)`](routine-api-visitor-disposed-063f1e6c00.md), [`routine:api.visitor_evidence(uuid,uuid)`](routine-api-visitor-evidence-b5805c9518.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:api.visitor_upload_begin(uuid,uuid,integer,jsonb)`](routine-api-visitor-upload-begin-273929b69d.md), [`routine:api.visitor_upload_finish(uuid,jsonb,text)`](routine-api-visitor-upload-finish-f003dd94d0.md)
- Write · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_cleanup(integer,boolean)`](routine-api-visitor-cleanup-9af357da41.md), [`routine:api.visitor_disposed(uuid,jsonb)`](routine-api-visitor-disposed-063f1e6c00.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:api.visitor_upload_begin(uuid,uuid,integer,jsonb)`](routine-api-visitor-upload-begin-273929b69d.md), [`routine:api.visitor_upload_finish(uuid,jsonb,text)`](routine-api-visitor-upload-finish-f003dd94d0.md)

## Connections

- Target of mentions (inferred) · [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_disposed(uuid,jsonb)`](routine-api-visitor-disposed-063f1e6c00.md), [`routine:api.visitor_upload_begin(uuid,uuid,integer,jsonb)`](routine-api-visitor-upload-begin-273929b69d.md), [`routine:api.visitor_upload_finish(uuid,jsonb,text)`](routine-api-visitor-upload-finish-f003dd94d0.md)
- Target of reads (inferred) · [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_cleanup(integer,boolean)`](routine-api-visitor-cleanup-9af357da41.md), [`routine:api.visitor_disposal(integer)`](routine-api-visitor-disposal-32623208db.md), [`routine:api.visitor_disposed(uuid,jsonb)`](routine-api-visitor-disposed-063f1e6c00.md), [`routine:api.visitor_evidence(uuid,uuid)`](routine-api-visitor-evidence-b5805c9518.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:api.visitor_upload_begin(uuid,uuid,integer,jsonb)`](routine-api-visitor-upload-begin-273929b69d.md), [`routine:api.visitor_upload_finish(uuid,jsonb,text)`](routine-api-visitor-upload-finish-f003dd94d0.md), [`routine:catalogue.check_visitor_release()`](routine-catalogue-check-visitor-release-98e5c40a5c.md), [`routine:catalogue.visitor_limits(uuid,text)`](routine-catalogue-visitor-limits-0e373b1c2b.md), [`routine:sources.check_visitor_key()`](routine-sources-check-visitor-key-242b6294b1.md)
- Target of writes (inferred) · [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_cleanup(integer,boolean)`](routine-api-visitor-cleanup-9af357da41.md), [`routine:api.visitor_disposed(uuid,jsonb)`](routine-api-visitor-disposed-063f1e6c00.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:api.visitor_upload_begin(uuid,uuid,integer,jsonb)`](routine-api-visitor-upload-begin-273929b69d.md), [`routine:api.visitor_upload_finish(uuid,jsonb,text)`](routine-api-visitor-upload-finish-f003dd94d0.md), [`routine:catalogue.isolate_visitor_restore()`](routine-catalogue-isolate-visitor-restore-e6fe62bf0a.md), [`routine:catalogue.visitor_closed()`](routine-catalogue-visitor-closed-d3ab9f3139.md)
