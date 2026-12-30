# catalogue.exclusions

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Explicit withdrawal prevents an import from restoring an offer without review.

**table** · internal · `009_catalogue`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `item_id` | `uuid` | no |  | Stable item within its preparation. May be absent for a whole-resource request. |
| `listing_id` | `uuid` | no |  | Catalogue-local identity with its own selection history. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `exclusions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `exclusions_catalogue_id_listing_id_fkey` · `FOREIGN KEY (catalogue_id, listing_id) REFERENCES catalogue.listings(catalogue_id, listing_id)`
  - 0..many children to 1 parent · [`table:catalogue.listings`](table-catalogue-listings.md)
- `exclusions_item_id_fkey` · `FOREIGN KEY (item_id) REFERENCES preparation.items(item_id)`
  - 0..many children to 1 parent · [`table:preparation.items`](table-preparation-items.md)
- `exclusions_pkey` · `PRIMARY KEY (catalogue_id, item_id)`
- `exclusions_pkey` · `CREATE UNIQUE INDEX exclusions_pkey ON catalogue.exclusions USING btree (catalogue_id, item_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid)`](routine-api-adoption-resolve-5ddf10c61d.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.withdraw_listing(uuid,uuid,uuid,text)`](routine-api-withdraw-listing-a4955ce5e8.md), [`routine:api.withdrawal_status(uuid,uuid,text[])`](routine-api-withdrawal-status-af1901b63f.md)
- Write · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.withdraw_listing(uuid,uuid,uuid,text)`](routine-api-withdraw-listing-a4955ce5e8.md)

## Connections

- Target of mentions (inferred) · [`routine:catalogue.record_withdrawal()`](routine-catalogue-record-withdrawal-2651de1870.md)
- Target of reads (inferred) · [`routine:api.withdrawal_status(uuid,uuid,text[])`](routine-api-withdrawal-status-af1901b63f.md), [`routine:catalogue.advance_simple(catalogue.adoptions,uuid,text)`](routine-catalogue-advance-simple-f0e2d2cc38.md), [`routine:catalogue.proposed(uuid)`](routine-catalogue-proposed-039e4d4933.md), [`routine:catalogue.record_withdrawal()`](routine-catalogue-record-withdrawal-2651de1870.md)
- Target of writes (inferred) · [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md), [`routine:catalogue.install_group(uuid,uuid,uuid,uuid,uuid[],uuid[],text)`](routine-catalogue-install-group-1f2b69d619.md)
