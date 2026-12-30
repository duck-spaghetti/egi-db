# catalogue.release_coverage

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Selected eligibility decision for the release and exact boundary.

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
| `territory_id` | `uuid` | no |  | Stable geographic area. Its boundary is versioned independently. |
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

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md)
- Write · [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md)

## Connections

- Target of reads (inferred) · [`routine:catalogue.area_allowed(jsonb,uuid,uuid,uuid)`](routine-catalogue-area-allowed-1a78a5af1e.md), [`routine:catalogue.copy_release(catalogue.releases)`](routine-catalogue-copy-release-11e10d4961.md)
- Target of writes (inferred) · [`routine:catalogue.copy_release(catalogue.releases)`](routine-catalogue-copy-release-11e10d4961.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md)
