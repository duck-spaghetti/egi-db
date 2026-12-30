# catalogue.offer_assignments

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Unique current catalogue destination for one source item.

**table** · internal · `009_catalogue`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `item_id` | `uuid` | no |  | Stable item within its preparation. May be absent for a whole-resource request. |
| `listing_id` | `uuid` | no |  | Catalogue-local identity with its own selection history. |

## Keys and rules

- `offer_assignments_catalogue_id_listing_id_fkey` · `FOREIGN KEY (catalogue_id, listing_id) REFERENCES catalogue.listings(catalogue_id, listing_id)`
  - 0..many children to 1 parent · [`table:catalogue.listings`](table-catalogue-listings.md)
- `offer_assignments_item_id_fkey` · `FOREIGN KEY (item_id) REFERENCES preparation.items(item_id)`
  - 0..many children to 1 parent · [`table:preparation.items`](table-preparation-items.md)
- `offer_assignments_pkey` · `PRIMARY KEY (catalogue_id, item_id)`
- `listing_assignments` · `CREATE INDEX listing_assignments ON catalogue.offer_assignments USING btree (listing_id, item_id)`
- `offer_assignments_pkey` · `CREATE UNIQUE INDEX offer_assignments_pkey ON catalogue.offer_assignments USING btree (catalogue_id, item_id)`

## Connections

- Target of reads (inferred) · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid)`](routine-api-adoption-resolve-5ddf10c61d.md), [`routine:api.withdrawal_status(uuid,uuid,text[])`](routine-api-withdrawal-status-af1901b63f.md), [`routine:catalogue.advance_simple(catalogue.adoptions,uuid,text)`](routine-catalogue-advance-simple-f0e2d2cc38.md), [`routine:catalogue.install_group(uuid,uuid,uuid,uuid,uuid[],uuid[],text)`](routine-catalogue-install-group-1f2b69d619.md), [`routine:catalogue.signal_change()`](routine-catalogue-signal-change-ebcaff1d78.md), [`routine:catalogue.signal_gap()`](routine-catalogue-signal-gap-af1d18cdfd.md)
- Target of writes (inferred) · [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md), [`routine:catalogue.advance_simple(catalogue.adoptions,uuid,text)`](routine-catalogue-advance-simple-f0e2d2cc38.md), [`routine:catalogue.install_group(uuid,uuid,uuid,uuid,uuid[],uuid[],text)`](routine-catalogue-install-group-1f2b69d619.md)
