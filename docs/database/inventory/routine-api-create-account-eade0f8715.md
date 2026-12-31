# api.create_account(text,text,text,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Invite one editorial account under an administrator.

**routine** · installed, consumer migration planned · `002_access`

`(login text, display text, role text, token_hash text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Administrator only. A login is unique. Look it up before retrying and never reuse a disclosed invitation.

### Example

```sql
SELECT * FROM api.create_account('testeditor','Other editor','moderator',:invitation_hash);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/actors.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)
- Write · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.events`](table-access-events.md), [`table:access.invitations`](table-access-invitations.md), [`table:sources.registry_events`](table-sources-registry-events.md)

## Connections

- Calls (inferred) · [`routine:access.create_person(text,text,text,text,uuid)`](routine-access-create-person-f52701bf29.md), [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md)
