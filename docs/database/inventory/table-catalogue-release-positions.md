# catalogue.release_positions

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Reviewed address position per selected site binding.

**table** · internal · `011_publication`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `release_id` | `uuid` | no |  | Exact catalogue release to which this selection or decision belongs. |
| `listing_id` | `uuid` | no |  | Catalogue-local identity with its own selection history. |
| `binding_id` | `uuid` | no |  | Service site to which this frozen position assessment belongs. |
| `binding_version` | `uuid` | no |  | Exact binding and overrides, preserved across unrelated service edits. |
| `address_id` | `uuid` | no |  | Stable address identity inside a location. |
| `review_id` | `uuid` | no |  | Decision identifier binding a review to an exact candidate. |

## Keys and rules

- `release_positions_pkey` · `PRIMARY KEY (release_id, listing_id, binding_id, address_id)`
- `release_positions_release_id_listing_id_fkey` · `FOREIGN KEY (release_id, listing_id) REFERENCES catalogue.release_entries(release_id, listing_id)`
  - 0..many children to 1 parent · [`table:catalogue.release_entries`](table-catalogue-release-entries.md)
- `release_positions_review_id_fkey` · `FOREIGN KEY (review_id) REFERENCES geo.reviews(review_id)`
  - 0..many children to 1 parent · [`table:geo.reviews`](table-geo-reviews.md)
- `release_positions_pkey` · `CREATE UNIQUE INDEX release_positions_pkey ON catalogue.release_positions USING btree (release_id, listing_id, binding_id, address_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON catalogue.release_positions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md)
- Write · [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md)

## Connections

- Target of reads (inferred) · [`routine:catalogue."position"(jsonb,uuid,uuid,uuid,uuid,uuid)`](routine-catalogue-position-acc0ec283d.md), [`routine:catalogue.copy_release(catalogue.releases)`](routine-catalogue-copy-release-11e10d4961.md)
- Target of writes (inferred) · [`routine:catalogue.copy_release(catalogue.releases)`](routine-catalogue-copy-release-11e10d4961.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md)
