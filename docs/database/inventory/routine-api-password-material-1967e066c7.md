# api.password_material(text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Return verification material for an active account to the trusted authentication broker.

**routine** · planned · `002_access`

`(login text) → TABLE(account_id uuid, role text, password_hash text, totp_secret text)`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_session_broker EXECUTE

## Connections

- Calls (inferred) · [`routine:access.member(name)`](routine-access-member-f0f663bfba.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.identities`](table-access-identities.md)
