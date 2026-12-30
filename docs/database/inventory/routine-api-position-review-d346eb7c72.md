# api.position_review(uuid,uuid,uuid,uuid,boolean,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Review a position against the current item, address and site binding.

**routine** · installed, consumer migration planned · `010_moderation`

`(p_scope uuid, p_target uuid, p_job uuid, p_observation uuid, p_approve boolean, p_reason text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Review one observation against the current target. If the site changed, request another candidate instead of approving stale coordinates.

### Example

```sql
SELECT * FROM api.position_review(:scope,:target,:job,:observation,true,'Checked the entrance');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/10-moderation.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:cards.addresses`](table-cards-addresses.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:geo.active_address_builds`](table-geo-active-address-builds.md), [`table:geo.observations`](table-geo-observations.md), [`table:geo.position_jobs`](table-geo-position-jobs.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)
- Write · [`table:access.events`](table-access-events.md), [`table:access.grants`](table-access-grants.md), [`table:access.scopes`](table-access-scopes.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.events`](table-catalogue-events.md), [`table:catalogue.public_changes`](table-catalogue-public-changes.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:geo.geocoding_cache`](table-geo-geocoding-cache.md), [`table:geo.reviews`](table-geo-reviews.md), [`table:preparation.history`](table-preparation-history.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:sources.registry`](table-sources-registry.md), [`table:sources.registry_events`](table-sources-registry-events.md)

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md), [`routine:geo.require_job(uuid,uuid,uuid)`](routine-geo-require-job-7f53ea347b.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md)
- Mentions (inferred) · [`table:geo.position_jobs`](table-geo-position-jobs.md)
- Reads (inferred) · [`table:geo.observations`](table-geo-observations.md)
- Writes (inferred) · [`table:geo.geocoding_cache`](table-geo-geocoding-cache.md), [`table:geo.reviews`](table-geo-reviews.md)
