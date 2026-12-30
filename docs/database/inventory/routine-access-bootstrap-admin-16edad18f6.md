# access.bootstrap_admin(text,text,text)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Create the initial administrator invitation on a new installation. Operator only.

**routine** · internal · `002_access`

`(login text, display text, token_hash text) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.create_person(text,text,text,text,uuid)`](routine-access-create-person-f52701bf29.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md)
