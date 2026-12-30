# api.open_session(uuid,text,text,boolean)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Record the broker authentication result with a fresh token digest.

**routine** · planned · `002_access`

`(account uuid, token_hash text, method text, second_factor boolean) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_session_broker EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md)
- Mentions (inferred) · [`table:access.accounts`](table-access-accounts.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.identities`](table-access-identities.md)
- Writes (inferred) · [`table:access.events`](table-access-events.md), [`table:access.sessions`](table-access-sessions.md)
