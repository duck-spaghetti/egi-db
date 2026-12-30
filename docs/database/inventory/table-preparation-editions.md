# preparation.editions

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Complete receipt for a verified ordered delivery in one preparation.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `edition_id` | `uuid` | no | gen_random_uuid() | Frozen structured delivery receipt. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `source_id` | `uuid` | no |  | Registered origin of the material. |
| `delivery_id` | `uuid` | no |  | Producer retry identity, scoped by source and workspace. |
| `manifest` | `jsonb` | no |  | Declared delivery scope and ordered member pins including expected record counts. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `received_at` | `timestamp with time zone` | no | clock_timestamp() | Instant the database accepted the observation. |

## Keys and rules

- `editions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `editions_pkey` · `PRIMARY KEY (edition_id)`
- `editions_preparation_id_edition_id_key` · `UNIQUE (preparation_id, edition_id)`
- `editions_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES preparation.preparations(preparation_id)`
  - 0..many children to 1 parent · [`table:preparation.preparations`](table-preparation-preparations.md)
- `editions_preparation_id_source_id_delivery_id_key` · `UNIQUE (preparation_id, source_id, delivery_id)`
- `editions_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)`
  - 0..many children to 1 parent · [`table:sources.registry`](table-sources-registry.md)
- `editions_pkey` · `CREATE UNIQUE INDEX editions_pkey ON preparation.editions USING btree (edition_id)`
- `editions_preparation_id_edition_id_key` · `CREATE UNIQUE INDEX editions_preparation_id_edition_id_key ON preparation.editions USING btree (preparation_id, edition_id)`
- `editions_preparation_id_source_id_delivery_id_key` · `CREATE UNIQUE INDEX editions_preparation_id_source_id_delivery_id_key ON preparation.editions USING btree (preparation_id, source_id, delivery_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.edition_receipts(uuid,uuid)`](routine-api-edition-receipts-465420451a.md), [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md)
- Write · [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md)

## Connections

- Target of mentions (inferred) · [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md)
- Target of reads (inferred) · [`routine:api.edition_receipts(uuid,uuid)`](routine-api-edition-receipts-465420451a.md), [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md), [`routine:preparation.edition_receipt(uuid)`](routine-preparation-edition-receipt-a73fba3751.md)
- Target of references (catalogue) · [`constraint:preparation.edition_members.edition_members_preparation_id_edition_id_fkey`](table-preparation-edition-members.md)
- Target of writes (inferred) · [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md)
