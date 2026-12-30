# preparation.normalized_subjects

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

One normalized subject from a source record. No entity is implied.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep frozen members and their evidence while referenced. Recovery creates new work.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `subject_id` | `uuid` | no | gen_random_uuid() | Local normalized subject identity for this observation. |
| `record_version` | `uuid` | no |  | Exact captured instance of a record. |
| `kind` | `text` | no |  | Discriminator constrained to the supported kinds in this domain. |
| `normalized` | `jsonb` | no |  | Structured interpretation input independent of the original claim. |

## Keys and rules

- `normalized_subjects_kind_check` · `CHECK ((kind = ANY (ARRAY['organization'::text, 'location'::text, 'service'::text, 'record'::text])))`
- `normalized_subjects_normalized_check` · `CHECK ((jsonb_typeof(normalized) = 'object'::text))`
- `normalized_subjects_pkey` · `PRIMARY KEY (subject_id)`
- `normalized_subjects_record_version_fkey` · `FOREIGN KEY (record_version) REFERENCES preparation.record_versions(record_version)`
  - 0..many children to 1 parent · [`table:preparation.record_versions`](table-preparation-record-versions.md)
- `normalized_subjects_pkey` · `CREATE UNIQUE INDEX normalized_subjects_pkey ON preparation.normalized_subjects USING btree (subject_id)`

## Connections

- Target of reads (inferred) · [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
- Target of references (catalogue) · [`constraint:preparation.interpretations.interpretations_subject_id_fkey`](table-preparation-interpretations.md)
- Target of writes (inferred) · [`routine:preparation.observe(uuid,uuid,uuid,uuid,uuid,uuid,integer,jsonb,bytea,text,text,jsonb,text)`](routine-preparation-observe-0c0f22df42.md)
