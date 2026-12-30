# api.transport_finish(uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/transports.md) · [Index](inventory-api.md)

Check totals and complete trip coverage, then seal a new edition or verify exact semantic replay.

**routine** · planned · `003_transports`

`(p_load uuid) → text`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_transport_loader EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:transports.loading(uuid)`](routine-transports-loading-579e8f20bd.md), [`routine:transports.same_export(uuid,uuid)`](routine-transports-same-export-f9901c6c53.md)
- Mentions (inferred) · [`table:transports.versions`](table-transports-versions.md)
- Reads (inferred) · [`table:transports.departures`](table-transports-departures.md), [`table:transports.patterns`](table-transports-patterns.md), [`table:transports.trips`](table-transports-trips.md), [`table:transports.versions`](table-transports-versions.md)
- Writes (inferred) · [`table:transports.departures`](table-transports-departures.md), [`table:transports.patterns`](table-transports-patterns.md), [`table:transports.trips`](table-transports-trips.md), [`table:transports.versions`](table-transports-versions.md)
