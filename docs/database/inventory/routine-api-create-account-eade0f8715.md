# api.create_account(text,text,text,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Invite one editorial account under an administrator.

**routine** · planned · `002_access`

`(login text, display text, role text, token_hash text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.create_person(text,text,text,text,uuid)`](routine-access-create-person-f52701bf29.md), [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md)
