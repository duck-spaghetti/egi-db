# preparation.acquisition_links

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Authorized reuse of an original, independent of all other workspaces.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep frozen members and their evidence while referenced. Recovery creates new work.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `acquisition_id` | `uuid` | no |  | Exact observation of an original, independent of byte identity. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `acquisition_links_acquisition_id_fkey` · `FOREIGN KEY (acquisition_id) REFERENCES sources.acquisitions(acquisition_id)`
  - 0..many children to 1 parent · [`table:sources.acquisitions`](table-sources-acquisitions.md)
- `acquisition_links_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `acquisition_links_pkey` · `PRIMARY KEY (preparation_id, acquisition_id)`
- `acquisition_links_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES preparation.preparations(preparation_id)`
  - 0..many children to 1 parent · [`table:preparation.preparations`](table-preparation-preparations.md)
- `acquisition_links_pkey` · `CREATE UNIQUE INDEX acquisition_links_pkey ON preparation.acquisition_links USING btree (preparation_id, acquisition_id)`
- `acquisition_users` · `CREATE INDEX acquisition_users ON preparation.acquisition_links USING btree (acquisition_id, preparation_id)`

## Connections

- Target of reads (inferred) · [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:preparation.require_acquisition(uuid,uuid,boolean)`](routine-preparation-require-acquisition-8f0b7afef8.md)
- Target of references (catalogue) · [`constraint:preparation.acquisition_records.acquisition_records_preparation_id_acquisition_id_fkey`](table-preparation-acquisition-records.md), [`constraint:preparation.edition_members.edition_members_preparation_id_acquisition_id_fkey`](table-preparation-edition-members.md)
- Target of writes (inferred) · [`routine:api.preparation_link(uuid,uuid,bigint,uuid)`](routine-api-preparation-link-af6eb61a1a.md)
