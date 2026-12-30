# transports.validate_identity(text,text)

[Home](../../README.md) · [Domain](../../domains/transports.md) · [Contract](../../contracts/transports.md) · [Index](inventory-transports.md)

Internal operation under the domain owner

**routine** · internal · `003_transports`

`(p_feed text, p_version text) → void`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md)
- Target of calls (inferred) · [`routine:api.transport_begin_load(text,text,text,text,jsonb)`](routine-api-transport-begin-load-9b2f9a2a1a.md), [`routine:api.transport_version(text,text)`](routine-api-transport-version-44851407cd.md), [`routine:transports.exact(text,text)`](routine-transports-exact-8d7510359e.md)
