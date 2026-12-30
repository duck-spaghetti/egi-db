# api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Register a version-bound position request and inspect any approved matching cache entry.

**routine** · planned · `010_moderation`

`(p_domain text, p_scope uuid, p_target uuid, p_version uuid, p_binding uuid, p_address uuid, p_method text, p_build uuid, p_request uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:geo.current_target(text,uuid,uuid,uuid,uuid,uuid,boolean)`](routine-geo-current-target-7f48b1b633.md), [`routine:geo.pin(uuid)`](routine-geo-pin-90c6475ca2.md)
- Mentions (inferred) · [`table:geo.position_jobs`](table-geo-position-jobs.md)
- Reads (inferred) · [`table:geo.geocoding_cache`](table-geo-geocoding-cache.md), [`table:geo.observations`](table-geo-observations.md), [`table:geo.position_jobs`](table-geo-position-jobs.md)
- Writes (inferred) · [`table:geo.position_jobs`](table-geo-position-jobs.md)
