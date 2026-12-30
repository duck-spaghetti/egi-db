# api.position_observe(uuid,uuid,uuid,double precision,double precision,text,text,numeric)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Record a successful or missing point with precision, attribution and optional confidence.

**routine** · installed, consumer migration planned · `010_moderation`

`(p_scope uuid, p_target uuid, p_job uuid, p_lon double precision, p_lat double precision, p_accuracy text, p_attribution text, p_confidence numeric DEFAULT NULL::numeric) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_importer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Record precision and attribution for the same address. An edited binding or stale job raises 40001. A candidate still requires review.

### Example

```sql
SELECT * FROM api.position_observe(:scope,:target,:job,12.5,41.9,'entrance','Synthetic address',0.9);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/10-moderation.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:cards.addresses`](table-cards-addresses.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:geo.active_address_builds`](table-geo-active-address-builds.md), [`table:geo.observations`](table-geo-observations.md), [`table:geo.position_jobs`](table-geo-position-jobs.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.preparations`](table-preparation-preparations.md)
- Write · [`table:geo.observations`](table-geo-observations.md)

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:geo.point(double precision,double precision)`](routine-geo-point-6920b1f57e.md), [`routine:geo.require_job(uuid,uuid,uuid)`](routine-geo-require-job-7f53ea347b.md)
- Mentions (inferred) · [`table:geo.observations`](table-geo-observations.md), [`table:geo.position_jobs`](table-geo-position-jobs.md)
- Reads (inferred) · [`table:geo.observations`](table-geo-observations.md)
- Writes (inferred) · [`table:geo.observations`](table-geo-observations.md)
