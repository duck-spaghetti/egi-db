# api.position_impacts(uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Identify every working use of a shared location in this catalogue.

**routine** · installed, consumer migration planned · `010_moderation`

`(p_catalogue uuid, p_location uuid) → TABLE(listing_id uuid, listing_version uuid, binding_id uuid, binding_version uuid)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

List affected memberships for this exact location revision. An unselected site has no impacts. Recheck after a new adoption.

### Example

```sql
SELECT * FROM api.position_impacts(:catalogue,:location_revision);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/10-moderation.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md)

## Connections

- Calls (inferred) · [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md)
- Reads (inferred) · [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md)
