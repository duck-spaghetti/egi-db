# api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Register a version-bound position request and inspect any approved matching cache entry.

**routine** · installed, consumer migration planned · `010_moderation`

`(p_domain text, p_scope uuid, p_target uuid, p_version uuid, p_binding uuid, p_address uuid, p_method text, p_build uuid, p_request uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_importer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Lock the target version, address and method. Reuse an exact request. An incompatible cache entry cannot supply a position.

### Example

```sql
SELECT * FROM api.position_request('catalogue',:catalogue,:listing,:version,:binding,:address,'local-1',NULL,:request);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/10-moderation.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:cards.addresses`](table-cards-addresses.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:geo.active_address_builds`](table-geo-active-address-builds.md), [`table:geo.geocoding_cache`](table-geo-geocoding-cache.md), [`table:geo.observations`](table-geo-observations.md), [`table:geo.position_jobs`](table-geo-position-jobs.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.preparations`](table-preparation-preparations.md)
- Write · [`table:geo.position_jobs`](table-geo-position-jobs.md)

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:geo.current_target(text,uuid,uuid,uuid,uuid,uuid,boolean)`](routine-geo-current-target-7f48b1b633.md), [`routine:geo.pin(uuid)`](routine-geo-pin-90c6475ca2.md)
- Mentions (inferred) · [`table:geo.position_jobs`](table-geo-position-jobs.md)
- Reads (inferred) · [`table:geo.geocoding_cache`](table-geo-geocoding-cache.md), [`table:geo.observations`](table-geo-observations.md), [`table:geo.position_jobs`](table-geo-position-jobs.md)
- Writes (inferred) · [`table:geo.position_jobs`](table-geo-position-jobs.md)
