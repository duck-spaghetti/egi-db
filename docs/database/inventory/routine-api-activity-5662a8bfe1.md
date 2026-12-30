# api.activity(timestamp with time zone,integer,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/readers.md) · [Index](inventory-api.md)

Page operator event identifiers across domains without revealing credentials or original documents.

**routine** · planned · `012_readers`

`(p_since timestamp with time zone, p_limit integer DEFAULT 100, p_offset integer DEFAULT 0) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.events`](table-access-events.md), [`table:catalogue.decisions`](table-catalogue-decisions.md), [`table:catalogue.events`](table-catalogue-events.md), [`table:geo.reviews`](table-geo-reviews.md), [`table:preparation.history`](table-preparation-history.md), [`table:sources.registry_events`](table-sources-registry-events.md)
