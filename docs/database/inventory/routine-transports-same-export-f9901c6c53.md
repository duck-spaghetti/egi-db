# transports.same_export(uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/transports.md) · [Contract](../../contracts/transports.md) · [Index](inventory-transports.md)

Compare both resolved trip and departure sets across editions independently of input sequence and local numbers.

**routine** · internal · `003_transports`

`(a uuid, b uuid) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:transports.departures`](table-transports-departures.md), [`table:transports.trips`](table-transports-trips.md)
- Target of calls (inferred) · [`routine:api.transport_finish(uuid)`](routine-api-transport-finish-60150a86c8.md)
