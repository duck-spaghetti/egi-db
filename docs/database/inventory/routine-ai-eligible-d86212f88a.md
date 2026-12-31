# ai.eligible(ai.jobs)

[Home](../../README.md) · [Domain](../../domains/ai.md) · [Contract](../../contracts/ai.md) · [Index](inventory-ai.md)

Recheck the actor, active configuration and evidence before using a queued job.

**routine** · internal · `008_ai`

`(job ai.jobs) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md)
- Target of calls (inferred) · [`routine:api.ai_claim(uuid)`](routine-api-ai-claim-52bf9f3055.md), [`routine:api.ai_dispatch(uuid,uuid)`](routine-api-ai-dispatch-7eb757fb13.md), [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:api.ai_heartbeat(uuid,uuid,uuid)`](routine-api-ai-heartbeat-b8f5cdad08.md), [`routine:api.ai_read(uuid,uuid,integer)`](routine-api-ai-read-d3e87e6658.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md)
