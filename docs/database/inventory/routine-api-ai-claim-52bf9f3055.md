# api.ai_claim(uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Lease one eligible job without exposing raw storage metadata.

**routine** · planned · `008_ai`

`(p_process uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_ai_worker EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:ai.eligible(ai.jobs)`](routine-ai-eligible-d86212f88a.md), [`routine:ai.worker()`](routine-ai-worker-eb4afecc16.md)
- Mentions (inferred) · [`table:ai.jobs`](table-ai-jobs.md)
- Reads (inferred) · [`table:ai.configurations`](table-ai-configurations.md), [`table:ai.jobs`](table-ai-jobs.md)
- Writes (inferred) · [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md)
