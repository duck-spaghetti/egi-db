# catalogue.release_entries

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

One public candidate service version per catalogue identity.

**table** · internal · `011_publication`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `release_id` | `uuid` | no |  | Immutable vocabulary edition. |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `listing_id` | `uuid` | no |  | Catalogue-local identity with its own selection history. |
| `listing_version` | `uuid` | no |  | Exact listing revision identifier. |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `verification_id` | `uuid` | yes |  | Pinned editorial attestation, null when no check was recorded. |
| `sort_name` | `text` | no |  | Deterministic ordering prefix, up to 400 lowercase characters in C collation. |

## Keys and rules

- `release_entries_catalogue_id_listing_id_fkey` · `FOREIGN KEY (catalogue_id, listing_id) REFERENCES catalogue.listings(catalogue_id, listing_id)`
  - 0..many children to 1 parent · [`table:catalogue.listings`](table-catalogue-listings.md)
- `release_entries_catalogue_id_release_id_fkey` · `FOREIGN KEY (catalogue_id, release_id) REFERENCES catalogue.releases(catalogue_id, release_id)`
  - 0..many children to 1 parent · [`table:catalogue.releases`](table-catalogue-releases.md)
- `release_entries_listing_id_listing_version_fkey` · `FOREIGN KEY (listing_id, listing_version) REFERENCES catalogue.listing_versions(listing_id, listing_version)`
  - 0..many children to 1 parent · [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md)
- `release_entries_pkey` · `PRIMARY KEY (release_id, listing_id)`
- `release_entries_release_id_listing_version_key` · `UNIQUE (release_id, listing_version)`
- `release_entries_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES cards.service_revisions(revision_id)`
  - 0..many children to 1 parent · [`table:cards.service_revisions`](table-cards-service-revisions.md)
- `release_entries_verification_id_fkey` · `FOREIGN KEY (verification_id) REFERENCES catalogue.verifications(verification_id)`
  - 0..many children to 0..1 parent · [`table:catalogue.verifications`](table-catalogue-verifications.md)
- `release_entries_pkey` · `CREATE UNIQUE INDEX release_entries_pkey ON catalogue.release_entries USING btree (release_id, listing_id)`
- `release_entries_release_id_listing_version_key` · `CREATE UNIQUE INDEX release_entries_release_id_listing_version_key ON catalogue.release_entries USING btree (release_id, listing_version)`
- `release_names` · `CREATE INDEX release_names ON catalogue.release_entries USING gin (sort_name public.gin_trgm_ops) WITH (fastupdate=off)`
- `release_page` · `CREATE INDEX release_page ON catalogue.release_entries USING btree (release_id, sort_name, listing_id)`
- `release_service` · `CREATE INDEX release_service ON catalogue.release_entries USING btree (revision_id, release_id)`
- `release_support` · `CREATE INDEX release_support ON catalogue.release_entries USING btree (listing_version, release_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON catalogue.release_entries FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of reads (inferred) · [`routine:api.contributions(uuid,uuid,uuid,integer,integer)`](routine-api-contributions-d596488500.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_compare(uuid,uuid,uuid,integer,integer)`](routine-api-release-compare-227ea46adf.md), [`routine:api.release_history(uuid,integer,integer)`](routine-api-release-history-613f1bfd06.md), [`routine:catalogue.assert_releasable(catalogue.releases,uuid)`](routine-catalogue-assert-releasable-52dbd4fb25.md), [`routine:catalogue.copy_release(catalogue.releases)`](routine-catalogue-copy-release-11e10d4961.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md)
- Target of references (catalogue) · [`constraint:catalogue.release_aliases.release_aliases_release_id_listing_id_fkey`](table-catalogue-release-aliases.md), [`constraint:catalogue.release_coverage.release_coverage_release_id_listing_id_fkey`](table-catalogue-release-coverage.md), [`constraint:catalogue.release_positions.release_positions_release_id_listing_id_fkey`](table-catalogue-release-positions.md)
- Target of writes (inferred) · [`routine:catalogue.copy_release(catalogue.releases)`](routine-catalogue-copy-release-11e10d4961.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md)
