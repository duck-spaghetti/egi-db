# transports.check_ids(text[])

[Home](../../README.md) · [Domain](../../domains/transports.md) · [Contract](../../contracts/transports.md) · [Index](inventory-transports.md)

Internal operation under the domain owner

**routine** · internal · `003_transports`

`(ids text[]) → void`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md)
- Target of calls (inferred) · [`routine:api.transport_departures(text,text,text[],text[])`](routine-api-transport-departures-818cf6f693.md), [`routine:api.transport_trip_patterns(text,text,text[])`](routine-api-transport-trip-patterns-eaca4d6c19.md)
