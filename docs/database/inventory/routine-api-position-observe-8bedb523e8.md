# api.position_observe(uuid,uuid,uuid,double precision,double precision,text,text,numeric)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Record a successful or missing point with precision, attribution and optional confidence.

**routine** · planned · `010_moderation`

`(p_scope uuid, p_target uuid, p_job uuid, p_lon double precision, p_lat double precision, p_accuracy text, p_attribution text, p_confidence numeric DEFAULT NULL::numeric) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:geo.point(double precision,double precision)`](routine-geo-point-6920b1f57e.md), [`routine:geo.require_job(uuid,uuid,uuid)`](routine-geo-require-job-7f53ea347b.md)
- Mentions (inferred) · [`table:geo.observations`](table-geo-observations.md), [`table:geo.position_jobs`](table-geo-position-jobs.md)
- Reads (inferred) · [`table:geo.observations`](table-geo-observations.md)
- Writes (inferred) · [`table:geo.observations`](table-geo-observations.md)
