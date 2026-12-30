# api.verify_session(text,text,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Verify a bearer digest, refresh idle expiry and bind one actor and purpose to this transaction.

**routine** · planned · `002_access`

`(p_token_hash text, p_purpose text, p_resource uuid DEFAULT NULL::uuid, p_item uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md)
- Mentions (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.sessions`](table-access-sessions.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.sessions`](table-access-sessions.md)
- Writes (inferred) · [`table:access.request_actors`](table-access-request-actors.md), [`table:access.sessions`](table-access-sessions.md)
