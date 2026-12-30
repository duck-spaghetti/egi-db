# api.ai_heartbeat(uuid,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Extend a current lease if eligibility and cancellation still permit.

**routine** · planned · `008_ai`

`(p_job uuid, p_lease uuid, p_dispatch uuid) → boolean`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_ai_worker EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:ai.eligible(ai.jobs)`](routine-ai-eligible-d86212f88a.md), [`routine:ai.leased(uuid,uuid,uuid)`](routine-ai-leased-5630f764a2.md)
- Mentions (inferred) · [`table:ai.jobs`](table-ai-jobs.md)
- Writes (inferred) · [`table:ai.jobs`](table-ai-jobs.md)
