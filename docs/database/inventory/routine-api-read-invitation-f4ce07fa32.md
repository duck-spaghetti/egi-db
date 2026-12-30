# api.read_invitation(text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Check eligibility to redeem an invitation without exposing account credentials.

**routine** · planned · `002_access`

`(token_hash text) → TABLE(account_id uuid, login_name text, display_name text, role text)`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_session_broker EXECUTE

## Connections

- Calls (inferred) · [`routine:access.member(name)`](routine-access-member-f0f663bfba.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.invitations`](table-access-invitations.md)
