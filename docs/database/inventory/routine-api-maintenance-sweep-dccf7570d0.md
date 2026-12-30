# api.maintenance_sweep(integer,boolean)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/operations.md) · [Index](inventory-api.md)

Inspect or retire bounded batches of expired private data and uncertain work.

**routine** · planned · `013_operations`

`(p_limit integer DEFAULT 500, p_apply boolean DEFAULT false) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_maintenance EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md)
- Reads (inferred) · [`table:access.request_actors`](table-access-request-actors.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:catalogue.submissions`](table-catalogue-submissions.md), [`table:geo.geocoding_cache`](table-geo-geocoding-cache.md)
- Writes (inferred) · [`table:access.events`](table-access-events.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:catalogue.submissions`](table-catalogue-submissions.md), [`table:geo.geocoding_cache`](table-geo-geocoding-cache.md)
