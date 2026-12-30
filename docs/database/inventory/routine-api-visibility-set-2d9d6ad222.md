# api.visibility_set(uuid,text,uuid,boolean,bigint,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/publication.md) · [Index](inventory-api.md)

Apply or lift a current restriction on a listing, location, address or point.

**routine** · installed, consumer migration planned · `011_publication`

`(p_catalogue uuid, p_kind text, p_target uuid, p_hidden boolean, p_expected bigint, p_reason text) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. If the [registry protocol](../../contracts/sources.md) applies, mark the secondary pending, begin the fence in this transaction and reconcile after commit.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Changing current visibility increments invalidation counters. Reusing an old policy version raises 40001. History and restored content honor the new decision.

### Example

```sql
SELECT * FROM api.visibility_set(:catalogue,'location',:location,true,:policy_revision,'Hide this site');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/11-publication.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:cards.addresses`](table-cards-addresses.md), [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.release_dependencies`](table-catalogue-release-dependencies.md), [`table:catalogue.releases`](table-catalogue-releases.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md), [`view:catalogue.shared_entities`](view-catalogue-shared-entities.md)
- Write · [`table:access.events`](table-access-events.md), [`table:access.grants`](table-access-grants.md), [`table:access.scopes`](table-access-scopes.md), [`table:access.visibility_policies`](table-access-visibility-policies.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.events`](table-catalogue-events.md), [`table:catalogue.public_changes`](table-catalogue-public-changes.md), [`table:catalogue.public_state`](table-catalogue-public-state.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:sources.registry`](table-sources-registry.md), [`table:sources.registry_events`](table-sources-registry-events.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.invalidate(uuid,boolean)`](routine-catalogue-invalidate-e61877c9b3.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md)
- Reads (inferred) · [`table:cards.addresses`](table-cards-addresses.md), [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.release_dependencies`](table-catalogue-release-dependencies.md), [`table:catalogue.releases`](table-catalogue-releases.md), [`view:catalogue.shared_entities`](view-catalogue-shared-entities.md)
- Writes (inferred) · [`table:access.visibility_policies`](table-access-visibility-policies.md)
