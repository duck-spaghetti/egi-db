# access.require_write()

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Internal operation under the domain owner

**routine** · internal · `001_platform`

`() → void`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md)
- Target of calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:api.accept_invitation(text,text,text,text,text,text)`](routine-api-accept-invitation-f6c0f9ddf4.md), [`routine:api.close_session(text)`](routine-api-close-session-7431813bf1.md), [`routine:api.open_session(uuid,text,text,boolean)`](routine-api-open-session-580b5e3c2e.md), [`routine:api.transport_begin_load(text,text,text,text,jsonb)`](routine-api-transport-begin-load-9b2f9a2a1a.md), [`routine:api.verify_session(text,text,uuid,uuid)`](routine-api-verify-session-75b24ba8f7.md), [`routine:transports.loading(uuid)`](routine-transports-loading-579e8f20bd.md)
