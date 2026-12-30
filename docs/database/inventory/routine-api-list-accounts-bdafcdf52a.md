# api.list_accounts()

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Inspect the editorial account directory as an administrator.

**routine** · installed, consumer migration planned · `002_access`

`() → TABLE(account_id uuid, login_name text, display_name text, role text, state text, created_at timestamp with time zone, open_sessions bigint, invitation_expires_at timestamp with time zone)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Administrator only. Refresh to observe current activation state. Do not send this directory to anonymous clients.

### Example

```sql
SELECT * FROM api.list_accounts();
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/02-access.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.invitations`](table-access-invitations.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md)

## Connections

- Calls (inferred) · [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.invitations`](table-access-invitations.md), [`table:access.sessions`](table-access-sessions.md)
