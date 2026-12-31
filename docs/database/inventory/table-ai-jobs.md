# ai.jobs

[Home](../../README.md) · [Domain](../../domains/ai.md) · [Contract](../../contracts/ai.md) · [Index](inventory-ai.md)

One authorized interpretation input, bounded claim and eventual outcome.

**table** · internal · `008_ai`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Maintenance clears terminal inputs and redaction spans after 30 days. Expired dispatch remains financially uncertain.

Restrict payloads, leases, charges and redaction information to authorized actors. No provider credentials belong here.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `job_id` | `uuid` | no | gen_random_uuid() | AI interpretation job tied to the exact input and cost configuration. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `actor_id` | `uuid` | no |  | Principal who requested the AI interpretation. |
| `configuration_id` | `uuid` | no |  | Exact immutable model and cost configuration. |
| `assertion_id` | `uuid` | yes |  | Documentary claim tied to a locator. |
| `input_digest` | `text` | no |  | Fingerprint of the exact eligible, redacted request context. |
| `input_text` | `text` | yes |  | Redacted authorized excerpt. Null after retirement. |
| `redactions` | `int4range[]` | yes |  | Zero-based half-open spans in Unicode characters. Absent after private payload expiry. |
| `status` | `text` | no |  | Current lifecycle state. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `worker` | `uuid` | yes |  | Registered worker actor, absent before claim. |
| `process_id` | `uuid` | yes |  | Process correlation UUID supplied on claim. Null while unassigned. |
| `lease_hash` | `text` | yes |  | Digest of the one-time random lease. Never return the stored hash. |
| `lease_expires` | `timestamp with time zone` | yes |  | Exclusive deadline for the current worker lease. |
| `dispatch_id` | `uuid` | yes |  | One-time send authorization. Absent unless reserved. |
| `dispatched_at` | `timestamp with time zone` | yes |  | Time the unique dispatch was recorded. Null before dispatch. |
| `completed_at` | `timestamp with time zone` | yes |  | Time work finished. Absent while incomplete. |
| `cancelled_at` | `timestamp with time zone` | yes |  | Durable cancellation time. Null before cancellation. |
| `failure` | `text` | yes |  | Safe diagnostic code, absent on success. |
| `result_digest` | `text` | yes |  | Digest for exact settlement replay. Null before a reported result. |

## Keys and rules

- `jobs_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `jobs_assertion_id_fkey` · `FOREIGN KEY (assertion_id) REFERENCES preparation.assertions(assertion_id)`
  - 0..many children to 0..1 parent · [`table:preparation.assertions`](table-preparation-assertions.md)
- `jobs_check` · `CHECK (((dispatch_id IS NULL) = (dispatched_at IS NULL)))`
- `jobs_configuration_id_fkey` · `FOREIGN KEY (configuration_id) REFERENCES ai.configurations(configuration_id)`
  - 0..many children to 1 parent · [`table:ai.configurations`](table-ai-configurations.md)
- `jobs_dispatch_id_key` · `UNIQUE (dispatch_id)`
- `jobs_failure_check` · `CHECK ((failure = ANY (ARRAY['invalid'::text, 'provider'::text, 'timeout'::text, 'refused'::text, 'transport'::text, 'expired'::text, 'policy'::text, 'budget'::text])))`
- `jobs_pkey` · `PRIMARY KEY (job_id)`
- `jobs_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES preparation.preparations(preparation_id)`
  - 0..many children to 1 parent · [`table:preparation.preparations`](table-preparation-preparations.md)
- `jobs_status_check` · `CHECK ((status = ANY (ARRAY['queued'::text, 'leased'::text, 'dispatched'::text, 'succeeded'::text, 'failed'::text, 'cancelled'::text, 'uncertain'::text])))`
- `jobs_worker_fkey` · `FOREIGN KEY (worker) REFERENCES access.actors(actor_id)`
  - 0..many children to 0..1 parent · [`table:access.actors`](table-access-actors.md)
- `claimable` · `CREATE INDEX claimable ON ai.jobs USING btree (created_at, job_id) WHERE (status = ANY (ARRAY['queued'::text, 'leased'::text]))`
- `jobs_dispatch_id_key` · `CREATE UNIQUE INDEX jobs_dispatch_id_key ON ai.jobs USING btree (dispatch_id)`
- `jobs_of_preparation` · `CREATE INDEX jobs_of_preparation ON ai.jobs USING btree (preparation_id, created_at DESC)`
- `jobs_pkey` · `CREATE UNIQUE INDEX jobs_pkey ON ai.jobs USING btree (job_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.ai_cancel(uuid,uuid)`](routine-api-ai-cancel-10c4522318.md), [`routine:api.ai_claim(uuid)`](routine-api-ai-claim-52bf9f3055.md), [`routine:api.ai_dispatch(uuid,uuid)`](routine-api-ai-dispatch-7eb757fb13.md), [`routine:api.ai_fail(uuid,uuid,uuid,text)`](routine-api-ai-fail-70bd965161.md), [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:api.ai_heartbeat(uuid,uuid,uuid)`](routine-api-ai-heartbeat-b8f5cdad08.md), [`routine:api.ai_read(uuid,uuid,integer)`](routine-api-ai-read-d3e87e6658.md), [`routine:api.ai_reconcile(uuid,jsonb,text)`](routine-api-ai-reconcile-e7ac9f17fb.md), [`routine:api.ai_request(uuid,uuid,uuid)`](routine-api-ai-request-d5a54343f0.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.maintenance_sweep(integer,boolean)`](routine-api-maintenance-sweep-dccf7570d0.md), [`routine:api.operations_queue(integer,integer)`](routine-api-operations-queue-6e448111b1.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md)
- Write · [`routine:api.ai_cancel(uuid,uuid)`](routine-api-ai-cancel-10c4522318.md), [`routine:api.ai_claim(uuid)`](routine-api-ai-claim-52bf9f3055.md), [`routine:api.ai_dispatch(uuid,uuid)`](routine-api-ai-dispatch-7eb757fb13.md), [`routine:api.ai_fail(uuid,uuid,uuid,text)`](routine-api-ai-fail-70bd965161.md), [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:api.ai_heartbeat(uuid,uuid,uuid)`](routine-api-ai-heartbeat-b8f5cdad08.md), [`routine:api.ai_reconcile(uuid,jsonb,text)`](routine-api-ai-reconcile-e7ac9f17fb.md), [`routine:api.ai_request(uuid,uuid,uuid)`](routine-api-ai-request-d5a54343f0.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md), [`routine:api.maintenance_sweep(integer,boolean)`](routine-api-maintenance-sweep-dccf7570d0.md), [`routine:api.position_review(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-position-review-d346eb7c72.md), [`routine:api.preparation_create(uuid,text,timestamp with time zone)`](routine-api-preparation-create-27eac0beb1.md), [`routine:api.preparation_ingest(uuid,uuid,uuid,uuid,uuid,bytea,jsonb)`](routine-api-preparation-ingest-857755a211.md), [`routine:api.preparation_link(uuid,uuid,bigint,uuid)`](routine-api-preparation-link-af6eb61a1a.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_relate(uuid,uuid,uuid,text,bigint,text)`](routine-api-preparation-relate-48ec87c0e7.md), [`routine:api.preparation_rename(uuid,uuid,bigint,text,text)`](routine-api-preparation-rename-0822e78e83.md), [`routine:api.preparation_run(uuid,uuid,text,text,jsonb,jsonb)`](routine-api-preparation-run-ed09e107d4.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.preparation_trash(uuid,bigint,boolean,text)`](routine-api-preparation-trash-de97e8be0f.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)

## Connections

- Target of mentions (inferred) · [`routine:ai.leased(uuid,uuid,uuid)`](routine-ai-leased-5630f764a2.md), [`routine:api.ai_cancel(uuid,uuid)`](routine-api-ai-cancel-10c4522318.md), [`routine:api.ai_claim(uuid)`](routine-api-ai-claim-52bf9f3055.md), [`routine:api.ai_dispatch(uuid,uuid)`](routine-api-ai-dispatch-7eb757fb13.md), [`routine:api.ai_fail(uuid,uuid,uuid,text)`](routine-api-ai-fail-70bd965161.md), [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:api.ai_heartbeat(uuid,uuid,uuid)`](routine-api-ai-heartbeat-b8f5cdad08.md), [`routine:api.ai_read(uuid,uuid,integer)`](routine-api-ai-read-d3e87e6658.md), [`routine:api.ai_reconcile(uuid,jsonb,text)`](routine-api-ai-reconcile-e7ac9f17fb.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md)
- Target of reads (inferred) · [`routine:ai.leased(uuid,uuid,uuid)`](routine-ai-leased-5630f764a2.md), [`routine:api.ai_cancel(uuid,uuid)`](routine-api-ai-cancel-10c4522318.md), [`routine:api.ai_claim(uuid)`](routine-api-ai-claim-52bf9f3055.md), [`routine:api.ai_read(uuid,uuid,integer)`](routine-api-ai-read-d3e87e6658.md), [`routine:api.ai_reconcile(uuid,jsonb,text)`](routine-api-ai-reconcile-e7ac9f17fb.md), [`routine:api.ai_request(uuid,uuid,uuid)`](routine-api-ai-request-d5a54343f0.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.maintenance_sweep(integer,boolean)`](routine-api-maintenance-sweep-dccf7570d0.md), [`routine:api.operations_queue(integer,integer)`](routine-api-operations-queue-6e448111b1.md), [`routine:catalogue.trace_release(uuid,boolean)`](routine-catalogue-trace-release-e34d6ca1b3.md)
- Target of references (catalogue) · [`constraint:ai.budget_reservations.budget_reservations_job_id_fkey`](table-ai-budget-reservations.md), [`constraint:ai.events.events_job_id_fkey`](table-ai-events.md), [`constraint:ai.requests.requests_job_id_fkey`](table-ai-requests.md), [`constraint:preparation.proposals.suggestion_origin`](table-preparation-proposals.md)
- Target of writes (inferred) · [`routine:ai.cancel_trashed()`](routine-ai-cancel-trashed-6f287e6b98.md), [`routine:api.ai_cancel(uuid,uuid)`](routine-api-ai-cancel-10c4522318.md), [`routine:api.ai_claim(uuid)`](routine-api-ai-claim-52bf9f3055.md), [`routine:api.ai_dispatch(uuid,uuid)`](routine-api-ai-dispatch-7eb757fb13.md), [`routine:api.ai_fail(uuid,uuid,uuid,text)`](routine-api-ai-fail-70bd965161.md), [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:api.ai_heartbeat(uuid,uuid,uuid)`](routine-api-ai-heartbeat-b8f5cdad08.md), [`routine:api.ai_reconcile(uuid,jsonb,text)`](routine-api-ai-reconcile-e7ac9f17fb.md), [`routine:api.ai_request(uuid,uuid,uuid)`](routine-api-ai-request-d5a54343f0.md), [`routine:api.maintenance_sweep(integer,boolean)`](routine-api-maintenance-sweep-dccf7570d0.md), [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md)
