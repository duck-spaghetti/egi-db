# preparation.preparations

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Flexible private container, possibly empty or limited to originals and partial records.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep frozen members and their evidence while referenced. Recovery creates new work.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `preparation_id` | `uuid` | no | gen_random_uuid() | Private workspace identity. No cross-workspace rights are implied. |
| `title` | `text` | no |  | Human-readable workspace title. |
| `created_by` | `uuid` | no |  | Creating actor. The first invitation is issued by the administrator before an actor exists. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `request_key` | `uuid` | no |  | Caller-assigned retry identifier within the actor and target. |
| `revision` | `bigint` | no | 0 | Monotone workspace revision guarding confirmation. |
| `latest_version` | `uuid` | yes |  | Last frozen selection. Null before the first freeze. |
| `intake_for` | `uuid` | yes |  | Owning catalogue of the protected Segnalazioni workspace. Null for reusable workspaces. |
| `expires_at` | `timestamp with time zone` | yes |  | Absolute expiry, exclusive. |
| `trashed_at` | `timestamp with time zone` | yes |  | Time the workspace left normal use. Null while active. |
| `purged_at` | `timestamp with time zone` | yes |  | Time maintenance retired the workspace. Null while still recoverable. |

## Keys and rules

- `preparation_head` · `FOREIGN KEY (preparation_id, latest_version) REFERENCES preparation.versions(preparation_id, version_id)`
  - 0..1 children to 0..1 parent · [`table:preparation.versions`](table-preparation-versions.md)
- `preparations_check` · `CHECK (((intake_for IS NULL) OR ((title = 'Segnalazioni'::text) AND (expires_at IS NULL) AND (trashed_at IS NULL) AND (purged_at IS NULL))))`
- `preparations_created_by_fkey` · `FOREIGN KEY (created_by) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `preparations_created_by_request_key_key` · `UNIQUE (created_by, request_key)`
- `preparations_intake_for_key` · `UNIQUE (intake_for)`
- `preparations_pkey` · `PRIMARY KEY (preparation_id)`
- `preparations_revision_check` · `CHECK ((revision >= 0))`
- `preparations_title_check` · `CHECK ((access.has_text(title) AND (length(title) <= 200)))`
- `protected_intake` · `FOREIGN KEY (intake_for) REFERENCES catalogue.catalogues(catalogue_id) DEFERRABLE INITIALLY DEFERRED`
  - 0..1 children to 0..1 parent · [`table:catalogue.catalogues`](table-catalogue-catalogues.md)
- `preparations_created_by_request_key_key` · `CREATE UNIQUE INDEX preparations_created_by_request_key_key ON preparation.preparations USING btree (created_by, request_key)`
- `preparations_intake_for_key` · `CREATE UNIQUE INDEX preparations_intake_for_key ON preparation.preparations USING btree (intake_for)`
- `preparations_pkey` · `CREATE UNIQUE INDEX preparations_pkey ON preparation.preparations USING btree (preparation_id)`
- `cancel_jobs` · `CREATE TRIGGER cancel_jobs AFTER UPDATE OF trashed_at ON preparation.preparations FOR EACH ROW WHEN ((new.trashed_at IS NOT NULL)) EXECUTE FUNCTION ai.cancel_trashed()`
  - [`routine:ai.cancel_trashed()`](routine-ai-cancel-trashed-6f287e6b98.md)
- `fence_trash` · `CREATE TRIGGER fence_trash AFTER UPDATE OF trashed_at ON preparation.preparations FOR EACH ROW WHEN (((new.trashed_at IS NOT NULL) AND (old.trashed_at IS NULL))) EXECUTE FUNCTION sources.policy_loss()`
  - [`routine:sources.policy_loss()`](routine-sources-policy-loss-807f430815.md)

## Connections

- Target of mentions (inferred) · [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.preparation_trash(uuid,bigint,boolean,text)`](routine-api-preparation-trash-de97e8be0f.md), [`routine:preparation.create_private(uuid,uuid,text,timestamp with time zone,uuid)`](routine-preparation-create-private-fa32fec6b3.md)
- Target of reads (inferred) · [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md), [`routine:ai.leased(uuid,uuid,uuid)`](routine-ai-leased-5630f764a2.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.catalogue_snapshot(uuid,text,uuid,uuid,uuid,text,timestamp with time zone,uuid)`](routine-api-catalogue-snapshot-7483e7b875.md), [`routine:api.preparation_freeze(uuid,uuid,bigint,text,uuid[])`](routine-api-preparation-freeze-2d8b23bf2d.md), [`routine:api.preparation_link(uuid,uuid,bigint,uuid)`](routine-api-preparation-link-af6eb61a1a.md), [`routine:api.preparation_list(boolean)`](routine-api-preparation-list-2f7a8f788f.md), [`routine:api.preparation_read(uuid,uuid,integer,integer)`](routine-api-preparation-read-a4d542bdbc.md), [`routine:api.preparation_relate(uuid,uuid,uuid,text,bigint,text)`](routine-api-preparation-relate-48ec87c0e7.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.preparation_trash(uuid,bigint,boolean,text)`](routine-api-preparation-trash-de97e8be0f.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.sync_stage(uuid,uuid,jsonb)`](routine-api-sync-stage-9beab0fda4.md), [`routine:catalogue.input_access(uuid,uuid,boolean)`](routine-catalogue-input-access-921899d9c9.md), [`routine:catalogue.intake_guard()`](routine-catalogue-intake-guard-792cc804c7.md), [`routine:catalogue.intake_ready(uuid,uuid)`](routine-catalogue-intake-ready-b0f2a29599.md), [`routine:preparation."freeze"(uuid,uuid,text,uuid[])`](routine-preparation-freeze-5dc6572950.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.create_private(uuid,uuid,text,timestamp with time zone,uuid)`](routine-preparation-create-private-fa32fec6b3.md), [`routine:preparation.live(uuid)`](routine-preparation-live-817b6653a9.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md), [`routine:sources.registry_policy()`](routine-sources-registry-policy-6a0d384119.md)
- Target of references (catalogue) · [`constraint:ai.jobs.jobs_preparation_id_fkey`](table-ai-jobs.md), [`constraint:ai.requests.requests_preparation_id_fkey`](table-ai-requests.md), [`constraint:catalogue.adoptions.adoptions_preparation_id_fkey`](table-catalogue-adoptions.md), [`constraint:catalogue.catalogues.catalogues_intake_id_fkey`](table-catalogue-catalogues.md), [`constraint:catalogue.reports.reports_preparation_id_fkey`](table-catalogue-reports.md), [`constraint:preparation.acquisition_links.acquisition_links_preparation_id_fkey`](table-preparation-acquisition-links.md), [`constraint:preparation.editions.editions_preparation_id_fkey`](table-preparation-editions.md), [`constraint:preparation.history.history_preparation_id_fkey`](table-preparation-history.md), [`constraint:preparation.items.items_preparation_id_fkey`](table-preparation-items.md), [`constraint:preparation.processing_runs.processing_runs_preparation_id_fkey`](table-preparation-processing-runs.md), [`constraint:preparation.proposals.proposals_preparation_id_fkey`](table-preparation-proposals.md), [`constraint:preparation.recipes.recipes_preparation_id_fkey`](table-preparation-recipes.md), [`constraint:preparation.records.records_preparation_id_fkey`](table-preparation-records.md), [`constraint:preparation.requests.requests_preparation_id_fkey`](table-preparation-requests.md), [`constraint:preparation.sync_plans.sync_plans_preparation_id_fkey`](table-preparation-sync-plans.md), [`constraint:preparation.sync_versions.sync_versions_preparation_id_fkey`](table-preparation-sync-versions.md), [`constraint:preparation.versions.versions_preparation_id_fkey`](table-preparation-versions.md)
- Target of writes (inferred) · [`routine:api.preparation_trash(uuid,bigint,boolean,text)`](routine-api-preparation-trash-de97e8be0f.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:preparation."freeze"(uuid,uuid,text,uuid[])`](routine-preparation-freeze-5dc6572950.md), [`routine:preparation.create_private(uuid,uuid,text,timestamp with time zone,uuid)`](routine-preparation-create-private-fa32fec6b3.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md)
