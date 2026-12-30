# api.revoke_session(uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Invalidate one session by internal identifier.

**routine** · planned · `002_access`

`(target uuid) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md)
- Mentions (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.sessions`](table-access-sessions.md)
- Writes (inferred) · [`table:access.events`](table-access-events.md), [`table:access.sessions`](table-access-sessions.md)
