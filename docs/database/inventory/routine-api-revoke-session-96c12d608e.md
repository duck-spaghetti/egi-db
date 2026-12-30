# api.revoke_session(uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Invalidate one session by internal identifier.

**routine** · installed, consumer migration planned · `002_access`

`(target uuid) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Verify the target owner or administrator scope. Re-read active sessions after a retry. Revocation is one-way.

### Example

```sql
SELECT * FROM api.revoke_session(:session);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/02-access.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md)
- Write · [`table:access.events`](table-access-events.md), [`table:access.sessions`](table-access-sessions.md)

## Connections

- Calls (inferred) · [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md)
- Mentions (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.sessions`](table-access-sessions.md)
- Writes (inferred) · [`table:access.events`](table-access-events.md), [`table:access.sessions`](table-access-sessions.md)
