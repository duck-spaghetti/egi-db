# access.create_person(text,text,text,text,uuid)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Create an account and related identity information under an authorized issuer.

**routine** · internal · `002_access`

`(login text, display text, role text, token_hash text, creator uuid) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.create_invitation(uuid,text,uuid)`](routine-access-create-invitation-6d7dbd2558.md)
- Target of calls (inferred) · [`routine:access.bootstrap_admin(text,text,text)`](routine-access-bootstrap-admin-16edad18f6.md), [`routine:api.create_account(text,text,text,text)`](routine-api-create-account-eade0f8715.md)
- Writes (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.events`](table-access-events.md)
