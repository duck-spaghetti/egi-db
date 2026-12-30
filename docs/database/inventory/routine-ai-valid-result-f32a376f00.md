# ai.valid_result(ai.jobs,jsonb)

[Home](../../README.md) · [Domain](../../domains/ai.md) · [Contract](../../contracts/ai.md) · [Index](inventory-ai.md)

Validate proposed output and quoted source spans for the exact submitted text.

**routine** · internal · `008_ai`

`(job ai.jobs, result jsonb) → boolean`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md)
- Target of calls (inferred) · [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md)
