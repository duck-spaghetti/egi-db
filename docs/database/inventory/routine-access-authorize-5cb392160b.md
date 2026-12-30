# access.authorize(boolean)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Internal operation under the domain owner

**routine** · internal · `001_platform`

`(ok boolean) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:access.register_machine(name,text)`](routine-access-register-machine-9d71708590.md), [`routine:api.accept_invitation(text,text,text,text,text,text)`](routine-api-accept-invitation-f6c0f9ddf4.md), [`routine:api.close_session(text)`](routine-api-close-session-7431813bf1.md), [`routine:api.open_session(uuid,text,text,boolean)`](routine-api-open-session-580b5e3c2e.md), [`routine:api.set_grants(text,uuid,uuid,text[])`](routine-api-set-grants-d36334733a.md), [`routine:api.verify_session(text,text,uuid,uuid)`](routine-api-verify-session-75b24ba8f7.md), [`routine:transports.loading(uuid)`](routine-transports-loading-579e8f20bd.md)
