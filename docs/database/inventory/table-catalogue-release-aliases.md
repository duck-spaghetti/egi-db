# catalogue.release_aliases

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Historical identifier resolved to a listing selected in this exact release.

**table** · internal · `011_publication`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `release_id` | `uuid` | no |  | Immutable vocabulary edition. |
| `old_id` | `uuid` | no |  | Superseded listing key valid for this release only. |
| `listing_id` | `uuid` | no |  | Catalogue-local identity with its own selection history. |

## Keys and rules

- `release_aliases_check` · `CHECK ((old_id <> listing_id))`
- `release_aliases_old_id_fkey` · `FOREIGN KEY (old_id) REFERENCES catalogue.listings(listing_id)`
  - 0..many children to 1 parent · [`table:catalogue.listings`](table-catalogue-listings.md)
- `release_aliases_pkey` · `PRIMARY KEY (release_id, old_id)`
- `release_aliases_release_id_listing_id_fkey` · `FOREIGN KEY (release_id, listing_id) REFERENCES catalogue.release_entries(release_id, listing_id)`
  - 0..many children to 1 parent · [`table:catalogue.release_entries`](table-catalogue-release-entries.md)
- `release_aliases_pkey` · `CREATE UNIQUE INDEX release_aliases_pkey ON catalogue.release_aliases USING btree (release_id, old_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON catalogue.release_aliases FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of reads (inferred) · [`routine:catalogue.copy_release(catalogue.releases)`](routine-catalogue-copy-release-11e10d4961.md), [`routine:catalogue.subject(jsonb,uuid)`](routine-catalogue-subject-cd6483e4c8.md)
- Target of writes (inferred) · [`routine:catalogue.copy_release(catalogue.releases)`](routine-catalogue-copy-release-11e10d4961.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md)
