# geo.service_coverage

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-geo.md)

Reviewed geographic eligibility, independent of physical site location.

**table** · internal · `010_moderation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep referenced builds and past decisions. Re-evaluate positions after address changes.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `membership_id` | `uuid` | no | gen_random_uuid() | Attributed geographic membership decision. |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `listing_id` | `uuid` | no |  | Catalogue-local identity with its own selection history. |
| `listing_version` | `uuid` | no |  | Exact listing revision identifier. |
| `territory_id` | `uuid` | no |  | Geographic scope. Null leaves this rule independent of territory. |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `eligible` | `boolean` | no |  | Whether this specific service version may be shown for the selected territory. |
| `explanation` | `text` | no |  | Reason for an independent decision about geographic eligibility. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `sequence` | `bigint` | no | identity always | Server-assigned ordering independent of the wall clock. |

## Keys and rules

- `service_coverage_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `service_coverage_catalogue_id_listing_id_fkey` · `FOREIGN KEY (catalogue_id, listing_id) REFERENCES catalogue.listings(catalogue_id, listing_id)`
  - 0..many children to 1 parent · [`table:catalogue.listings`](table-catalogue-listings.md)
- `service_coverage_explanation_check` · `CHECK (access.has_text(explanation))`
- `service_coverage_listing_id_listing_version_fkey` · `FOREIGN KEY (listing_id, listing_version) REFERENCES catalogue.listing_versions(listing_id, listing_version)`
  - 0..many children to 1 parent · [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md)
- `service_coverage_pkey` · `PRIMARY KEY (membership_id)`
- `service_coverage_sequence_key` · `UNIQUE (sequence)`
- `service_coverage_territory_id_revision_id_fkey` · `FOREIGN KEY (territory_id, revision_id) REFERENCES geo.territory_revisions(territory_id, revision_id)`
  - 0..many children to 1 parent · [`table:geo.territory_revisions`](table-geo-territory-revisions.md)
- `coverage_lookup` · `CREATE INDEX coverage_lookup ON geo.service_coverage USING btree (listing_version, territory_id, revision_id, sequence DESC)`
- `service_coverage_pkey` · `CREATE UNIQUE INDEX service_coverage_pkey ON geo.service_coverage USING btree (membership_id)`
- `service_coverage_sequence_key` · `CREATE UNIQUE INDEX service_coverage_sequence_key ON geo.service_coverage USING btree (sequence)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON geo.service_coverage FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of owned by (catalogue) · [`sequence:geo.service_coverage_sequence_seq`](sequence-geo-service-coverage-sequence-seq.md)
- Target of reads (inferred) · [`routine:catalogue.area_allowed(jsonb,uuid,uuid,uuid)`](routine-catalogue-area-allowed-1a78a5af1e.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md)
- Target of references (catalogue) · [`constraint:catalogue.release_coverage.release_coverage_membership_id_fkey`](table-catalogue-release-coverage.md)
- Target of writes (inferred) · [`routine:api.service_area(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-service-area-dbe6e8dde1.md)
