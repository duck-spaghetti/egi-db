# api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Settle known usage once and accept only eligible, verified proposals.

**routine** · planned · `008_ai`

`(p_job uuid, p_lease uuid, p_dispatch uuid, p_usage jsonb, p_result jsonb) → text`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_ai_worker EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:ai.eligible(ai.jobs)`](routine-ai-eligible-d86212f88a.md), [`routine:ai.leased(uuid,uuid,uuid)`](routine-ai-leased-5630f764a2.md), [`routine:ai.settle(ai.jobs,jsonb,uuid,text)`](routine-ai-settle-9df71862ea.md), [`routine:ai.valid_result(ai.jobs,jsonb)`](routine-ai-valid-result-f32a376f00.md)
- Mentions (inferred) · [`table:ai.jobs`](table-ai-jobs.md)
- Writes (inferred) · [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:preparation.proposals`](table-preparation-proposals.md)
