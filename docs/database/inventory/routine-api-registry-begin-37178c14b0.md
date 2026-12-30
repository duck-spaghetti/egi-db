# api.registry_begin(uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Bind the secondary pending marker to this permission transaction.

**routine** · planned · `004_sources`

`(p_nonce uuid) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_evidence_writer EXECUTE · egi_maintenance EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md)
- Reads (inferred) · [`table:sources.registry_events`](table-sources-registry-events.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)
- Writes (inferred) · [`table:sources.registry_fences`](table-sources-registry-fences.md)
