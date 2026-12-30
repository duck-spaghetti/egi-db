# ai.leased(uuid,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/ai.md) · [Contract](../../contracts/ai.md) · [Index](inventory-ai.md)

Validate the current worker, lease, dispatch and job before a transition.

**routine** · internal · `008_ai`

`(key uuid, secret uuid, dispatch uuid) → ai.jobs`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:ai.worker()`](routine-ai-worker-eb4afecc16.md)
- Mentions (inferred) · [`table:ai.jobs`](table-ai-jobs.md)
- Reads (inferred) · [`table:ai.jobs`](table-ai-jobs.md), [`table:preparation.preparations`](table-preparation-preparations.md)
- Target of calls (inferred) · [`routine:api.ai_dispatch(uuid,uuid)`](routine-api-ai-dispatch-7eb757fb13.md), [`routine:api.ai_fail(uuid,uuid,uuid,text)`](routine-api-ai-fail-70bd965161.md), [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:api.ai_heartbeat(uuid,uuid,uuid)`](routine-api-ai-heartbeat-b8f5cdad08.md)
