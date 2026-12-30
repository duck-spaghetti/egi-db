# api.transport_append(uuid,text,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/transports.md) · [Index](inventory-api.md)

Append one of three typed JSON sections in chunks of at most 5,000 rows.

**routine** · planned · `003_transports`

`(p_load uuid, p_part text, p_rows jsonb) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_transport_loader EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:transports.loading(uuid)`](routine-transports-loading-579e8f20bd.md)
- Reads (inferred) · [`table:transports.patterns`](table-transports-patterns.md)
- Writes (inferred) · [`table:transports.departures`](table-transports-departures.md), [`table:transports.patterns`](table-transports-patterns.md), [`table:transports.trips`](table-transports-trips.md)
