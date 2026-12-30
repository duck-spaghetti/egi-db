# preparation.acquisition_records

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Exact original or named extraction used for an observation.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep frozen members and their evidence while referenced. Recovery creates new work.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `acquisition_id` | `uuid` | no |  | Exact observation of an original, independent of byte identity. |
| `extraction_id` | `uuid` | yes |  | One immutable derived output. Omission selects the original where supported. |
| `record_version` | `uuid` | no |  | Exact captured instance of a record. |

## Keys and rules

- `acquisition_records_acquisition_id_extraction_id_fkey` · `FOREIGN KEY (acquisition_id, extraction_id) REFERENCES sources.extractions(acquisition_id, extraction_id)`
  - 0..many children to 0..1 parent · [`table:sources.extractions`](table-sources-extractions.md)
- `acquisition_records_pkey` · `PRIMARY KEY (record_version, acquisition_id)`
- `acquisition_records_preparation_id_acquisition_id_fkey` · `FOREIGN KEY (preparation_id, acquisition_id) REFERENCES preparation.acquisition_links(preparation_id, acquisition_id)`
  - 0..many children to 1 parent · [`table:preparation.acquisition_links`](table-preparation-acquisition-links.md)
- `acquisition_records_preparation_id_record_version_fkey` · `FOREIGN KEY (preparation_id, record_version) REFERENCES preparation.record_versions(preparation_id, record_version)`
  - 0..many children to 1 parent · [`table:preparation.record_versions`](table-preparation-record-versions.md)
- `acquisition_records_pkey` · `CREATE UNIQUE INDEX acquisition_records_pkey ON preparation.acquisition_records USING btree (record_version, acquisition_id)`

## Connections

- Target of reads (inferred) · [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md), [`routine:api.edition_value(uuid,uuid,text,text,jsonb)`](routine-api-edition-value-affe1abf53.md), [`routine:api.preparation_passage(uuid,uuid)`](routine-api-preparation-passage-001998925f.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
- Target of references (catalogue) · [`constraint:preparation.locators.locators_record_version_acquisition_id_fkey`](table-preparation-locators.md)
- Target of writes (inferred) · [`routine:preparation.observe(uuid,uuid,uuid,uuid,uuid,uuid,integer,jsonb,bytea,text,text,jsonb,text)`](routine-preparation-observe-0c0f22df42.md)
