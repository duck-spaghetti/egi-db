# api.deactivate_account(uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Disable an account and revoke its sessions while keeping its history.

**routine** · installed, consumer migration planned · `002_access`

`(account uuid) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. If the [registry protocol](../../contracts/sources.md) applies, mark the secondary pending, begin the fence in this transaction and reconcile after commit.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Administrator only. Confirm the inactive state and reconcile the secondary marker before retrying. This also ends current sessions.

### Example

```sql
SELECT * FROM api.deactivate_account(:account);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/02-access.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)
- Write · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.events`](table-access-events.md), [`table:access.invitations`](table-access-invitations.md), [`table:access.sessions`](table-access-sessions.md), [`table:sources.registry_events`](table-sources-registry-events.md)

## Connections

- Calls (inferred) · [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md)
- Mentions (inferred) · [`table:access.accounts`](table-access-accounts.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md)
- Writes (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.events`](table-access-events.md), [`table:access.invitations`](table-access-invitations.md), [`table:access.sessions`](table-access-sessions.md)
