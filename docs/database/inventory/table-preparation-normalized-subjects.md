# preparation.normalized_subjects

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

One normalized subject from a source record. No entity is implied.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `subject_id` | `uuid` | no | gen_random_uuid() | Local normalized subject identity for this observation. |
| `record_version` | `uuid` | no |  | Exact captured instance of a record. |
| `kind` | `text` | no |  | Type assigned during interpretation of a source record. |
| `normalized` | `jsonb` | no |  | Structured interpretation input independent of the original claim. |

## Keys and rules

- `normalized_subjects_kind_check` · `CHECK ((kind = ANY (ARRAY['organization'::text, 'location'::text, 'service'::text, 'record'::text])))`
- `normalized_subjects_normalized_check` · `CHECK ((jsonb_typeof(normalized) = 'object'::text))`
- `normalized_subjects_pkey` · `PRIMARY KEY (subject_id)`
- `normalized_subjects_record_version_fkey` · `FOREIGN KEY (record_version) REFERENCES preparation.record_versions(record_version)`
  - 0..many children to 1 parent · [`table:preparation.record_versions`](table-preparation-record-versions.md)
- `normalized_subjects_pkey` · `CREATE UNIQUE INDEX normalized_subjects_pkey ON preparation.normalized_subjects USING btree (subject_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)
- Write · [`routine:api.preparation_ingest(uuid,uuid,uuid,uuid,uuid,bytea,jsonb)`](routine-api-preparation-ingest-857755a211.md)

## Connections

- Target of reads (inferred) · [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:catalogue.trace_release(uuid,boolean)`](routine-catalogue-trace-release-e34d6ca1b3.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
- Target of references (catalogue) · [`constraint:preparation.interpretations.interpretations_subject_id_fkey`](table-preparation-interpretations.md)
- Target of writes (inferred) · [`routine:preparation.observe(uuid,uuid,uuid,uuid,uuid,uuid,integer,jsonb,bytea,text,text,jsonb,text)`](routine-preparation-observe-0c0f22df42.md)
