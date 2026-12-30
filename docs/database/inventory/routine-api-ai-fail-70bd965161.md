# api.ai_fail(uuid,uuid,uuid,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Record a bounded failure code and retain uncertain post-dispatch costs.

**routine** · planned · `008_ai`

`(p_job uuid, p_lease uuid, p_dispatch uuid, p_code text) → text`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_ai_worker EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:ai.leased(uuid,uuid,uuid)`](routine-ai-leased-5630f764a2.md)
- Mentions (inferred) · [`table:ai.jobs`](table-ai-jobs.md)
- Writes (inferred) · [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md)
