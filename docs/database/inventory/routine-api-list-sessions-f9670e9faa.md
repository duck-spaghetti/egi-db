# api.list_sessions(uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Inspect session metadata for a named account without bearer credentials.

**routine** · planned · `002_access`

`(account uuid) → TABLE(session_id uuid, method text, second_factor boolean, created_at timestamp with time zone, last_seen_at timestamp with time zone, expires_at timestamp with time zone)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md)
- Reads (inferred) · [`table:access.sessions`](table-access-sessions.md)
