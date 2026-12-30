# preparation.record_versions

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Observed raw value of one record within one run.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep frozen members and their evidence while referenced. Recovery creates new work.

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

## Connections

- Target of reads (inferred) · [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md), [`routine:api.edition_value(uuid,uuid,text,text,jsonb)`](routine-api-edition-value-affe1abf53.md), [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.preparation_passage(uuid,uuid)`](routine-api-preparation-passage-001998925f.md), [`routine:preparation.assertion_source(uuid,uuid,boolean)`](routine-preparation-assertion-source-d46a87c09e.md)
- Target of references (catalogue) · [`constraint:preparation.acquisition_records.acquisition_records_preparation_id_record_version_fkey`](table-preparation-acquisition-records.md), [`constraint:preparation.normalized_subjects.normalized_subjects_record_version_fkey`](table-preparation-normalized-subjects.md)
- Target of writes (inferred) · [`routine:preparation.observe(uuid,uuid,uuid,uuid,uuid,uuid,integer,jsonb,bytea,text,text,jsonb,text)`](routine-preparation-observe-0c0f22df42.md)
