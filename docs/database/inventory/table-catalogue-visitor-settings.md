# catalogue.visitor_settings

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

One catalogue’s reserved origin and effective visitor policy.

**table** · internal · `016_visitor_contributions`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `catalogue_id` | `uuid` | no |  | Catalogue owning this private intake workflow. |
| `source_id` | `uuid` | no |  | Dedicated source for individually admitted visitor acquisitions. |
| `revision` | `bigint` | no | 0 | Optimistic counter for policy edits. |
| `settings` | `jsonb` | no | '{"general": false, "max_bytes": 5242880, "max_files": 5, "attachments": false, "new_service": true, "total_bytes": 15728640, "reports_hour": 100, "uploads_hour": 500}'::jsonb | Manager-controlled submission flags, size ceilings and hourly quotas. |

## Keys and rules

- `visitor_settings_catalogue_id_fkey` · `FOREIGN KEY (catalogue_id) REFERENCES catalogue.catalogues(catalogue_id)`
  - 0..1 children to 1 parent · [`table:catalogue.catalogues`](table-catalogue-catalogues.md)
- `visitor_settings_pkey` · `PRIMARY KEY (catalogue_id)`
- `visitor_settings_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)`
  - 0..1 children to 1 parent · [`table:sources.registry`](table-sources-registry.md)
- `visitor_settings_source_id_key` · `UNIQUE (source_id)`
- `visitor_settings_pkey` · `CREATE UNIQUE INDEX visitor_settings_pkey ON catalogue.visitor_settings USING btree (catalogue_id)`
- `visitor_settings_source_id_key` · `CREATE UNIQUE INDEX visitor_settings_source_id_key ON catalogue.visitor_settings USING btree (source_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.evidence_begin(uuid,uuid,jsonb)`](routine-api-evidence-begin-d9f7f7e471.md), [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md), [`routine:api.evidence_step(uuid,text,text)`](routine-api-evidence-step-5745a48a07.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_relocate(uuid,uuid,bigint,double precision,double precision,text)`](routine-api-report-relocate-41820fbe0e.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_configure(uuid,bigint,jsonb,text)`](routine-api-visitor-configure-b274a0477b.md), [`routine:api.visitor_disposal(integer)`](routine-api-visitor-disposal-32623208db.md), [`routine:api.visitor_disposed(uuid,jsonb)`](routine-api-visitor-disposed-063f1e6c00.md), [`routine:api.visitor_evidence(uuid,uuid)`](routine-api-visitor-evidence-b5805c9518.md), [`routine:api.visitor_policy(uuid)`](routine-api-visitor-policy-81f2dd745e.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:api.visitor_upload_begin(uuid,uuid,integer,jsonb)`](routine-api-visitor-upload-begin-273929b69d.md), [`routine:api.visitor_upload_finish(uuid,jsonb,text)`](routine-api-visitor-upload-finish-f003dd94d0.md)
- Write · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.automation_grant(uuid,uuid,uuid,uuid,text,boolean,text)`](routine-api-automation-grant-e93dcf4b36.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.catalogue_settings(uuid,bigint,text[],jsonb,uuid[],text)`](routine-api-catalogue-settings-717dbf8f9b.md), [`routine:api.contact_protect(uuid,uuid,uuid,uuid,bigint,text)`](routine-api-contact-protect-b80f4e4d2d.md), [`routine:api.contact_resolve(uuid,uuid,bigint,text)`](routine-api-contact-resolve-5df165da48.md), [`routine:api.intake_setting(uuid,boolean,text)`](routine-api-intake-setting-55225c5d63.md), [`routine:api.position_review(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-position-review-d346eb7c72.md), [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.service_area(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-service-area-dbe6e8dde1.md), [`routine:api.translation_publish(uuid,uuid,uuid,uuid)`](routine-api-translation-publish-27420a46c9.md), [`routine:api.verify_listing(uuid,uuid,uuid,text,text,text,timestamp with time zone)`](routine-api-verify-listing-9228dd68a6.md), [`routine:api.visibility_set(uuid,text,uuid,boolean,bigint,text)`](routine-api-visibility-set-2d9d6ad222.md), [`routine:api.visitor_configure(uuid,bigint,jsonb,text)`](routine-api-visitor-configure-b274a0477b.md), [`routine:api.visitor_policy(uuid)`](routine-api-visitor-policy-81f2dd745e.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.withdraw_listing(uuid,uuid,uuid,text)`](routine-api-withdraw-listing-a4955ce5e8.md)

## Connections

- Target of reads (inferred) · [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_configure(uuid,bigint,jsonb,text)`](routine-api-visitor-configure-b274a0477b.md), [`routine:api.visitor_disposal(integer)`](routine-api-visitor-disposal-32623208db.md), [`routine:api.visitor_evidence(uuid,uuid)`](routine-api-visitor-evidence-b5805c9518.md), [`routine:api.visitor_policy(uuid)`](routine-api-visitor-policy-81f2dd745e.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:catalogue.check_visitor_release()`](routine-catalogue-check-visitor-release-98e5c40a5c.md), [`routine:catalogue.visitor_limits(uuid,text)`](routine-catalogue-visitor-limits-0e373b1c2b.md), [`routine:sources.check_visitor_origin()`](routine-sources-check-visitor-origin-970f64f7ac.md), [`routine:sources.visitor_writer(uuid)`](routine-sources-visitor-writer-a08b2d313d.md)
- Target of references (catalogue) · [`constraint:sources.visitor_uploads.visitor_uploads_catalogue_id_fkey`](table-sources-visitor-uploads.md)
- Target of writes (inferred) · [`routine:api.visitor_configure(uuid,bigint,jsonb,text)`](routine-api-visitor-configure-b274a0477b.md), [`routine:catalogue.isolate_visitor_restore()`](routine-catalogue-isolate-visitor-restore-e6fe62bf0a.md), [`routine:catalogue.provision_visitor(uuid,uuid)`](routine-catalogue-provision-visitor-8f7c398629.md)
