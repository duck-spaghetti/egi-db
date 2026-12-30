# catalogue.listing_versions

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Immutable service revision selected for one version of a listing.

**table** · internal · `009_catalogue`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `listing_version` | `uuid` | no | gen_random_uuid() | Exact listing revision identifier. |
| `listing_id` | `uuid` | no |  | Catalogue-local identity with its own selection history. |
| `prior` | `uuid` | yes |  | Prior version of this listing or null on creation. |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `listing_versions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `listing_versions_listing_id_fkey` · `FOREIGN KEY (listing_id) REFERENCES catalogue.listings(listing_id)`
  - 0..many children to 1 parent · [`table:catalogue.listings`](table-catalogue-listings.md)
- `listing_versions_listing_id_listing_version_key` · `UNIQUE (listing_id, listing_version)`
- `listing_versions_listing_id_prior_fkey` · `FOREIGN KEY (listing_id, prior) REFERENCES catalogue.listing_versions(listing_id, listing_version)`
  - 0..many children to 0..1 parent · [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md)
- `listing_versions_pkey` · `PRIMARY KEY (listing_version)`
- `listing_versions_reason_check` · `CHECK (access.has_text(reason))`
- `listing_versions_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES cards.service_revisions(revision_id)`
  - 0..many children to 1 parent · [`table:cards.service_revisions`](table-cards-service-revisions.md)
- `listing_versions_listing_id_listing_version_key` · `CREATE UNIQUE INDEX listing_versions_listing_id_listing_version_key ON catalogue.listing_versions USING btree (listing_id, listing_version)`
- `listing_versions_pkey` · `CREATE UNIQUE INDEX listing_versions_pkey ON catalogue.listing_versions USING btree (listing_version)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON catalogue.listing_versions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of reads (catalogue) · [`view:catalogue.shared_entities`](view-catalogue-shared-entities.md)
- Target of reads (inferred) · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid)`](routine-api-adoption-resolve-5ddf10c61d.md), [`routine:api.contact_protect(uuid,uuid,uuid,uuid,bigint,text)`](routine-api-contact-protect-b80f4e4d2d.md), [`routine:api.position_impacts(uuid,uuid)`](routine-api-position-impacts-962975381f.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:catalogue.assert_releasable(catalogue.releases,uuid)`](routine-catalogue-assert-releasable-52dbd4fb25.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md), [`routine:catalogue.trial_allowed(uuid,uuid,text,text,text)`](routine-catalogue-trial-allowed-fd3e6760b5.md), [`routine:geo.current_target(text,uuid,uuid,uuid,uuid,uuid,boolean)`](routine-geo-current-target-7f48b1b633.md)
- Target of references (catalogue) · [`constraint:catalogue.active_targets.active_targets_listing_id_listing_version_fkey`](table-catalogue-active-targets.md), [`constraint:catalogue.corrections.corrections_listing_version_fkey`](table-catalogue-corrections.md), [`constraint:catalogue.listing_versions.listing_versions_listing_id_prior_fkey`](table-catalogue-listing-versions.md), [`constraint:catalogue.listings.listing_head`](table-catalogue-listings.md), [`constraint:catalogue.moderation_withdrawals.moderation_withdrawals_listing_id_listing_version_fkey`](table-catalogue-moderation-withdrawals.md), [`constraint:catalogue.release_entries.release_entries_listing_id_listing_version_fkey`](table-catalogue-release-entries.md), [`constraint:catalogue.reports.reports_listing_id_listing_version_fkey`](table-catalogue-reports.md), [`constraint:catalogue.support.support_listing_version_fkey`](table-catalogue-support.md), [`constraint:catalogue.verifications.verifications_listing_version_fkey`](table-catalogue-verifications.md), [`constraint:geo.service_coverage.service_coverage_listing_id_listing_version_fkey`](table-geo-service-coverage.md)
- Target of writes (inferred) · [`routine:catalogue.advance_simple(catalogue.adoptions,uuid,text)`](routine-catalogue-advance-simple-f0e2d2cc38.md), [`routine:catalogue.install_group(uuid,uuid,uuid,uuid,uuid[],uuid[],text)`](routine-catalogue-install-group-1f2b69d619.md)
