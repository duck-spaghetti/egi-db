# api.transport_departures(text,text,text[],text[])

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/transports.md) · [Index](inventory-api.md)

Return boarding times grouped by stop, pattern and service for a specific feed edition.

**routine** · planned · `003_transports`

`(p_feed text, p_version text, p_stop_ids text[], p_route_ids text[] DEFAULT NULL::text[]) → TABLE(stop_id text, route_id text, direction_id text, headsign text, service_id text, minutes integer[])`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_transport_reader EXECUTE

## Connections

- Calls (inferred) · [`routine:transports.check_ids(text[])`](routine-transports-check-ids-b99365349c.md), [`routine:transports.exact(text,text)`](routine-transports-exact-8d7510359e.md)
- Reads (inferred) · [`table:transports.departures`](table-transports-departures.md), [`table:transports.patterns`](table-transports-patterns.md)
