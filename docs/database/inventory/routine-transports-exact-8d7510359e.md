# transports.exact(text,text)

[Home](../../README.md) · [Domain](../../domains/transports.md) · [Contract](../../contracts/transports.md) · [Index](inventory-transports.md)

Resolve a complete edition for an authorized machine or raise P0002 when absent.

**routine** · internal · `003_transports`

`(p_feed text, p_version text) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:transports.validate_identity(text,text)`](routine-transports-validate-identity-349cd6ef40.md)
- Reads (inferred) · [`table:transports.versions`](table-transports-versions.md)
- Target of calls (inferred) · [`routine:api.transport_departures(text,text,text[],text[])`](routine-api-transport-departures-818cf6f693.md), [`routine:api.transport_trip_patterns(text,text,text[])`](routine-api-transport-trip-patterns-eaca4d6c19.md)
