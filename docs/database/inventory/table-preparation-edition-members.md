# preparation.edition_members

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

A parsed acquisition and exact index run within a delivery.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `member_id` | `uuid` | no | gen_random_uuid() | Identity of one exact member in a frozen edition. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `edition_id` | `uuid` | no |  | Frozen structured delivery receipt. |
| `member_key` | `text` | no |  | Original producer name within the edition. |
| `ordinal` | `integer` | no |  | One-based position in the ordered collection. |
| `acquisition_id` | `uuid` | no |  | Exact observation of an original, independent of byte identity. |
| `run_id` | `uuid` | no |  | Attributed processing run. |

## Keys and rules

- `edition_members_edition_id_member_key_key` · `UNIQUE (edition_id, member_key)`
- `edition_members_edition_id_ordinal_key` · `UNIQUE (edition_id, ordinal)`
- `edition_members_member_key_check` · `CHECK (access.has_text(member_key))`
- `edition_members_ordinal_check` · `CHECK ((ordinal > 0))`
- `edition_members_pkey` · `PRIMARY KEY (member_id)`
- `edition_members_preparation_id_acquisition_id_fkey` · `FOREIGN KEY (preparation_id, acquisition_id) REFERENCES preparation.acquisition_links(preparation_id, acquisition_id)`
  - 0..many children to 1 parent · [`table:preparation.acquisition_links`](table-preparation-acquisition-links.md)
- `edition_members_preparation_id_edition_id_fkey` · `FOREIGN KEY (preparation_id, edition_id) REFERENCES preparation.editions(preparation_id, edition_id)`
  - 0..many children to 1 parent · [`table:preparation.editions`](table-preparation-editions.md)
- `edition_members_preparation_id_run_id_fkey` · `FOREIGN KEY (preparation_id, run_id) REFERENCES preparation.processing_runs(preparation_id, run_id)`
  - 0..many children to 1 parent · [`table:preparation.processing_runs`](table-preparation-processing-runs.md)
- `edition_members_edition_id_member_key_key` · `CREATE UNIQUE INDEX edition_members_edition_id_member_key_key ON preparation.edition_members USING btree (edition_id, member_key)`
- `edition_members_edition_id_ordinal_key` · `CREATE UNIQUE INDEX edition_members_edition_id_ordinal_key ON preparation.edition_members USING btree (edition_id, ordinal)`
- `edition_members_pkey` · `CREATE UNIQUE INDEX edition_members_pkey ON preparation.edition_members USING btree (member_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.edition_receipts(uuid,uuid)`](routine-api-edition-receipts-465420451a.md), [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md), [`routine:api.edition_value(uuid,uuid,text,text,jsonb)`](routine-api-edition-value-affe1abf53.md), [`routine:api.preparation_ingest(uuid,uuid,uuid,uuid,uuid,bytea,jsonb)`](routine-api-preparation-ingest-857755a211.md)
- Write · [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md)

## Connections

- Target of reads (inferred) · [`routine:api.edition_receipts(uuid,uuid)`](routine-api-edition-receipts-465420451a.md), [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md), [`routine:api.edition_value(uuid,uuid,text,text,jsonb)`](routine-api-edition-value-affe1abf53.md), [`routine:api.preparation_ingest(uuid,uuid,uuid,uuid,uuid,bytea,jsonb)`](routine-api-preparation-ingest-857755a211.md), [`routine:preparation.edition_receipt(uuid)`](routine-preparation-edition-receipt-a73fba3751.md)
- Target of writes (inferred) · [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md)
