# api.ai_cancel(uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Mark an outstanding job cancelled without releasing an uncertain reservation.

**routine** · planned · `008_ai`

`(p_preparation uuid, p_job uuid) → text`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md)
- Mentions (inferred) · [`table:ai.jobs`](table-ai-jobs.md)
- Reads (inferred) · [`table:ai.jobs`](table-ai-jobs.md)
- Writes (inferred) · [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md)
