# api.ai_dispatch(uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Revalidate authority and atomically reserve the worst-case cost before sending.

**routine** · planned · `008_ai`

`(p_job uuid, p_lease uuid) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_ai_worker EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:ai.cost(ai.configurations,integer,integer,integer)`](routine-ai-cost-6bed32897e.md), [`routine:ai.eligible(ai.jobs)`](routine-ai-eligible-d86212f88a.md), [`routine:ai.leased(uuid,uuid,uuid)`](routine-ai-leased-5630f764a2.md)
- Mentions (inferred) · [`table:ai.jobs`](table-ai-jobs.md)
- Reads (inferred) · [`table:ai.configurations`](table-ai-configurations.md)
- Writes (inferred) · [`table:ai.budget_periods`](table-ai-budget-periods.md), [`table:ai.budget_reservations`](table-ai-budget-reservations.md), [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md)
