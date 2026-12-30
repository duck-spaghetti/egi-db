# api.list_accounts()

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Inspect the editorial account directory as an administrator.

**routine** · planned · `002_access`

`() → TABLE(account_id uuid, login_name text, display_name text, role text, state text, created_at timestamp with time zone, open_sessions bigint, invitation_expires_at timestamp with time zone)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.invitations`](table-access-invitations.md), [`table:access.sessions`](table-access-sessions.md)
