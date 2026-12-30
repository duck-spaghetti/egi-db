# catalogue.release_coverage

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Selected eligibility decision for the release and exact boundary.

**table** · internal · `011_publication`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `release_id` | `uuid` | no |  | Immutable vocabulary edition. |
| `listing_id` | `uuid` | no |  | Catalogue-local identity with its own selection history. |
| `territory_id` | `uuid` | no |  | Geographic scope. Null leaves this rule independent of territory. |
| `membership_id` | `uuid` | no |  | Attributed geographic membership decision. |

## Keys and rules

- `release_coverage_membership_id_fkey` · `FOREIGN KEY (membership_id) REFERENCES geo.service_coverage(membership_id)`
  - 0..many children to 1 parent · [`table:geo.service_coverage`](table-geo-service-coverage.md)
- `release_coverage_pkey` · `PRIMARY KEY (release_id, listing_id, territory_id)`
- `release_coverage_release_id_listing_id_fkey` · `FOREIGN KEY (release_id, listing_id) REFERENCES catalogue.release_entries(release_id, listing_id)`
  - 0..many children to 1 parent · [`table:catalogue.release_entries`](table-catalogue-release-entries.md)
- `release_coverage_territory_id_fkey` · `FOREIGN KEY (territory_id) REFERENCES geo.territories(territory_id)`
  - 0..many children to 1 parent · [`table:geo.territories`](table-geo-territories.md)
- `release_coverage_pkey` · `CREATE UNIQUE INDEX release_coverage_pkey ON catalogue.release_coverage USING btree (release_id, listing_id, territory_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON catalogue.release_coverage FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of reads (inferred) · [`routine:catalogue.area_allowed(jsonb,uuid,uuid,uuid)`](routine-catalogue-area-allowed-1a78a5af1e.md), [`routine:catalogue.copy_release(catalogue.releases)`](routine-catalogue-copy-release-11e10d4961.md)
- Target of writes (inferred) · [`routine:catalogue.copy_release(catalogue.releases)`](routine-catalogue-copy-release-11e10d4961.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md)
