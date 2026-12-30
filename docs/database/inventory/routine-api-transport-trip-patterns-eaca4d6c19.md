# api.transport_trip_patterns(text,text,text[])

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/transports.md) · [Index](inventory-api.md)

Resolve exported trips to route, direction and headsign, including trips with no boardings.

**routine** · planned · `003_transports`

`(p_feed text, p_version text, p_trip_ids text[]) → TABLE(trip_id text, route_id text, direction_id text, headsign text)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_transport_reader EXECUTE

## Connections

- Calls (inferred) · [`routine:transports.check_ids(text[])`](routine-transports-check-ids-b99365349c.md), [`routine:transports.exact(text,text)`](routine-transports-exact-8d7510359e.md)
- Reads (inferred) · [`table:transports.patterns`](table-transports-patterns.md), [`table:transports.trips`](table-transports-trips.md)
