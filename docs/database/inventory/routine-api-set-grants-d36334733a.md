# api.set_grants(text,uuid,uuid,text[])

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Replace the exact capability set for an actor on a single scope.

**routine** · installed, consumer migration planned · `002_access`

`(p_kind text, p_resource uuid, p_actor uuid, p_rights text[]) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. If the [registry protocol](../../contracts/sources.md) applies, mark the secondary pending, begin the fence in this transaction and reconcile after commit.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Replace the complete capability set. Validate the resource, target actor and right names. A loss can require a pending registry marker.

### Example

```sql
SELECT * FROM api.set_grants('preparation',:preparation,:actor,'{read,evidence}');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/04-sources.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.scopes`](table-access-scopes.md), [`table:access.sessions`](table-access-sessions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)
- Write · [`table:access.events`](table-access-events.md), [`table:access.grants`](table-access-grants.md), [`table:sources.registry_events`](table-sources-registry-events.md)

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md), [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.scopes`](table-access-scopes.md)
- Writes (inferred) · [`table:access.events`](table-access-events.md), [`table:access.grants`](table-access-grants.md)
