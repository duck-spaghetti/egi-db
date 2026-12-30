# api.reissue_invitation(uuid,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Replace outstanding invitations for a pending account.

**routine** · planned · `002_access`

`(account uuid, token_hash text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.create_invitation(uuid,text,uuid)`](routine-access-create-invitation-6d7dbd2558.md), [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md)
- Mentions (inferred) · [`table:access.accounts`](table-access-accounts.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md)
