# access.require_admin()

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Require an administrator in the current authenticated request.

**routine** · internal · `002_access`

`() → access.accounts`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md)
- Mentions (inferred) · [`table:access.accounts`](table-access-accounts.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md)
- Target of calls (inferred) · [`routine:api.calendar_publish(text,uuid,uuid,jsonb,text)`](routine-api-calendar-publish-38a6761d2d.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.create_account(text,text,text,text)`](routine-api-create-account-eade0f8715.md), [`routine:api.deactivate_account(uuid)`](routine-api-deactivate-account-1908033d3f.md), [`routine:api.list_accounts()`](routine-api-list-accounts-bdafcdf52a.md), [`routine:api.list_sessions(uuid)`](routine-api-list-sessions-f9670e9faa.md), [`routine:api.register_language(text,text,text,text)`](routine-api-register-language-8b6d59dd8b.md), [`routine:api.reissue_invitation(uuid,text)`](routine-api-reissue-invitation-ade32f0830.md), [`routine:api.revoke_session(uuid)`](routine-api-revoke-session-96c12d608e.md), [`routine:api.source_admit(uuid,text)`](routine-api-source-admit-a884a58ac2.md), [`routine:api.territory_save(text,uuid,text,jsonb)`](routine-api-territory-save-1a49991a5e.md)
