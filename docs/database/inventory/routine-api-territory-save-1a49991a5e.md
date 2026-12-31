# api.territory_save(text,uuid,text,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Save a named territory and optional boundary against its expected revision.

**routine** · installed, consumer migration planned · `005_references`

`(p_code text, p_expected uuid, p_name text, p_boundary jsonb DEFAULT NULL::jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_reference_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Use null for the first revision. A stale expected revision fails with 40001. Supply longitude before latitude in EPSG:4326.

### Example

```sql
SELECT * FROM api.territory_save('058091',NULL,'Roma',:polygon);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/10-moderation.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:geo.territories`](table-geo-territories.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)
- Write · [`table:access.events`](table-access-events.md), [`table:access.grants`](table-access-grants.md), [`table:access.scopes`](table-access-scopes.md), [`table:geo.territories`](table-geo-territories.md), [`table:geo.territory_revisions`](table-geo-territory-revisions.md), [`table:sources.registry_events`](table-sources-registry-events.md)

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:access.open_scope(text,uuid,uuid,text[])`](routine-access-open-scope-42e4d85b5a.md), [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md)
- Mentions (inferred) · [`table:geo.territories`](table-geo-territories.md)
- Reads (inferred) · [`table:geo.territories`](table-geo-territories.md)
- Writes (inferred) · [`table:geo.territories`](table-geo-territories.md), [`table:geo.territory_revisions`](table-geo-territory-revisions.md)
