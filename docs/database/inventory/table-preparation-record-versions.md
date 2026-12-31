# preparation.record_versions

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Observed raw value of one record within one run.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `record_version` | `uuid` | no | gen_random_uuid() | Exact captured instance of a record. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `record_id` | `uuid` | no |  | Source record identity inside this preparation. |
| `run_id` | `uuid` | no |  | Attributed processing run. |
| `literal` | `jsonb` | no |  | Source claim before interpretation or editorial correction. |
| `ordinal` | `integer` | no |  | One-based position in the ordered collection. |

## Keys and rules

- `record_versions_ordinal_check` · `CHECK ((ordinal > 0))`
- `record_versions_pkey` · `PRIMARY KEY (record_version)`
- `record_versions_preparation_id_record_id_fkey` · `FOREIGN KEY (preparation_id, record_id) REFERENCES preparation.records(preparation_id, record_id)`
  - 0..many children to 1 parent · [`table:preparation.records`](table-preparation-records.md)
- `record_versions_preparation_id_record_version_key` · `UNIQUE (preparation_id, record_version)`
- `record_versions_preparation_id_run_id_fkey` · `FOREIGN KEY (preparation_id, run_id) REFERENCES preparation.processing_runs(preparation_id, run_id)`
  - 0..many children to 1 parent · [`table:preparation.processing_runs`](table-preparation-processing-runs.md)
- `record_versions_run_id_record_id_key` · `UNIQUE (run_id, record_id)`
- `record_versions_pkey` · `CREATE UNIQUE INDEX record_versions_pkey ON preparation.record_versions USING btree (record_version)`
- `record_versions_preparation_id_record_version_key` · `CREATE UNIQUE INDEX record_versions_preparation_id_record_version_key ON preparation.record_versions USING btree (preparation_id, record_version)`
- `record_versions_run_id_record_id_key` · `CREATE UNIQUE INDEX record_versions_run_id_record_id_key ON preparation.record_versions USING btree (run_id, record_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_claim(uuid)`](routine-api-ai-claim-52bf9f3055.md), [`routine:api.ai_dispatch(uuid,uuid)`](routine-api-ai-dispatch-7eb757fb13.md), [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:api.ai_heartbeat(uuid,uuid,uuid)`](routine-api-ai-heartbeat-b8f5cdad08.md), [`routine:api.ai_read(uuid,uuid,integer)`](routine-api-ai-read-d3e87e6658.md), [`routine:api.ai_request(uuid,uuid,uuid)`](routine-api-ai-request-d5a54343f0.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md), [`routine:api.edition_value(uuid,uuid,text,text,jsonb)`](routine-api-edition-value-affe1abf53.md), [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.preparation_passage(uuid,uuid)`](routine-api-preparation-passage-001998925f.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)
- Write · [`routine:api.preparation_ingest(uuid,uuid,uuid,uuid,uuid,bytea,jsonb)`](routine-api-preparation-ingest-857755a211.md)

## Connections

- Target of reads (inferred) · [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md), [`routine:api.edition_value(uuid,uuid,text,text,jsonb)`](routine-api-edition-value-affe1abf53.md), [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.preparation_passage(uuid,uuid)`](routine-api-preparation-passage-001998925f.md), [`routine:catalogue.check_machine(catalogue.adoptions,uuid,text)`](routine-catalogue-check-machine-cee818641b.md), [`routine:preparation.assertion_source(uuid,uuid,boolean)`](routine-preparation-assertion-source-d46a87c09e.md)
- Target of references (catalogue) · [`constraint:preparation.acquisition_records.acquisition_records_preparation_id_record_version_fkey`](table-preparation-acquisition-records.md), [`constraint:preparation.normalized_subjects.normalized_subjects_record_version_fkey`](table-preparation-normalized-subjects.md)
- Target of writes (inferred) · [`routine:preparation.observe(uuid,uuid,uuid,uuid,uuid,uuid,integer,jsonb,bytea,text,text,jsonb,text)`](routine-preparation-observe-0c0f22df42.md)
