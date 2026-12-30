# api.position_review(uuid,uuid,uuid,uuid,boolean,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Review a position against the current item, address and site binding.

**routine** · planned · `010_moderation`

`(p_scope uuid, p_target uuid, p_job uuid, p_observation uuid, p_approve boolean, p_reason text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md), [`routine:geo.require_job(uuid,uuid,uuid)`](routine-geo-require-job-7f53ea347b.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md)
- Mentions (inferred) · [`table:geo.position_jobs`](table-geo-position-jobs.md)
- Reads (inferred) · [`table:geo.observations`](table-geo-observations.md)
- Writes (inferred) · [`table:geo.geocoding_cache`](table-geo-geocoding-cache.md), [`table:geo.reviews`](table-geo-reviews.md)
