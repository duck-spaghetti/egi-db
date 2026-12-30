# preparation.records

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Stable producer record identity in a workspace.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `record_id` | `uuid` | no | gen_random_uuid() | Source record identity inside this preparation. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `source_id` | `uuid` | no |  | Registered origin of the material. |
| `record_key` | `text` | no |  | Stable producer row identifier in its source. |

## Keys and rules

- `records_pkey` · `PRIMARY KEY (record_id)`
- `records_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES preparation.preparations(preparation_id)`
  - 0..many children to 1 parent · [`table:preparation.preparations`](table-preparation-preparations.md)
- `records_preparation_id_record_id_key` · `UNIQUE (preparation_id, record_id)`
- `records_preparation_id_source_id_record_key_key` · `UNIQUE (preparation_id, source_id, record_key)`
- `records_record_key_check` · `CHECK (access.has_text(record_key))`
- `records_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)`
  - 0..many children to 1 parent · [`table:sources.registry`](table-sources-registry.md)
- `records_pkey` · `CREATE UNIQUE INDEX records_pkey ON preparation.records USING btree (record_id)`
- `records_preparation_id_record_id_key` · `CREATE UNIQUE INDEX records_preparation_id_record_id_key ON preparation.records USING btree (preparation_id, record_id)`
- `records_preparation_id_source_id_record_key_key` · `CREATE UNIQUE INDEX records_preparation_id_source_id_record_key_key ON preparation.records USING btree (preparation_id, source_id, record_key)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.edition_value(uuid,uuid,text,text,jsonb)`](routine-api-edition-value-affe1abf53.md), [`routine:api.preparation_ingest(uuid,uuid,uuid,uuid,uuid,bytea,jsonb)`](routine-api-preparation-ingest-857755a211.md), [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.preparation_passage(uuid,uuid)`](routine-api-preparation-passage-001998925f.md)
- Write · [`routine:api.preparation_ingest(uuid,uuid,uuid,uuid,uuid,bytea,jsonb)`](routine-api-preparation-ingest-857755a211.md)

## Connections

- Target of reads (inferred) · [`routine:api.edition_value(uuid,uuid,text,text,jsonb)`](routine-api-edition-value-affe1abf53.md), [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.preparation_passage(uuid,uuid)`](routine-api-preparation-passage-001998925f.md), [`routine:preparation.observe(uuid,uuid,uuid,uuid,uuid,uuid,integer,jsonb,bytea,text,text,jsonb,text)`](routine-preparation-observe-0c0f22df42.md)
- Target of references (catalogue) · [`constraint:preparation.record_versions.record_versions_preparation_id_record_id_fkey`](table-preparation-record-versions.md)
- Target of writes (inferred) · [`routine:preparation.observe(uuid,uuid,uuid,uuid,uuid,uuid,integer,jsonb,bytea,text,text,jsonb,text)`](routine-preparation-observe-0c0f22df42.md)
