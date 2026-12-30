# preparation.proposals

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

A selectable suggestion from an interpretation or authorized job.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `proposal_id` | `uuid` | no | gen_random_uuid() | Suggested change. Requires a separate accountable selection. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `interpretation_id` | `uuid` | yes |  | Attributed interpretation of one normalized subject. |
| `job_id` | `uuid` | yes |  | Durable AI job identity, absent for ordinary interpretations. |
| `actor_id` | `uuid` | no |  | Human or registered service actor responsible for this action. |
| `body` | `jsonb` | no |  | Untrusted candidate for explicit selection. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `selected_version` | `uuid` | yes |  | Item version produced by selection. Null while unselected. |

## Keys and rules

- `proposals_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `proposals_body_check` · `CHECK ((jsonb_typeof(body) = 'object'::text))`
- `proposals_check` · `CHECK ((num_nonnulls(interpretation_id, job_id) = 1))`
- `proposals_interpretation_id_fkey` · `FOREIGN KEY (interpretation_id) REFERENCES preparation.interpretations(interpretation_id)`
  - 0..many children to 0..1 parent · [`table:preparation.interpretations`](table-preparation-interpretations.md)
- `proposals_pkey` · `PRIMARY KEY (proposal_id)`
- `proposals_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES preparation.preparations(preparation_id)`
  - 0..many children to 1 parent · [`table:preparation.preparations`](table-preparation-preparations.md)
- `proposals_selected_version_fkey` · `FOREIGN KEY (selected_version) REFERENCES preparation.item_versions(item_version)`
  - 0..1 children to 0..1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `proposals_selected_version_key` · `UNIQUE (selected_version)`
- `suggestion_origin` · `FOREIGN KEY (job_id) REFERENCES ai.jobs(job_id)`
  - 0..many children to 0..1 parent · [`table:ai.jobs`](table-ai-jobs.md)
- `job_candidates` · `CREATE INDEX job_candidates ON preparation.proposals USING btree (job_id) WHERE (job_id IS NOT NULL)`
- `proposals_pkey` · `CREATE UNIQUE INDEX proposals_pkey ON preparation.proposals USING btree (proposal_id)`
- `proposals_selected_version_key` · `CREATE UNIQUE INDEX proposals_selected_version_key ON preparation.proposals USING btree (selected_version)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.ai_read(uuid,uuid,integer)`](routine-api-ai-read-d3e87e6658.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)
- Write · [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_ingest(uuid,uuid,uuid,uuid,uuid,bytea,jsonb)`](routine-api-preparation-ingest-857755a211.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)

## Connections

- Target of mentions (inferred) · [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md)
- Target of reads (inferred) · [`routine:api.ai_read(uuid,uuid,integer)`](routine-api-ai-read-d3e87e6658.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:catalogue.trace_release(uuid,boolean)`](routine-catalogue-trace-release-e34d6ca1b3.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
- Target of writes (inferred) · [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:preparation.observe(uuid,uuid,uuid,uuid,uuid,uuid,integer,jsonb,bytea,text,text,jsonb,text)`](routine-preparation-observe-0c0f22df42.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
