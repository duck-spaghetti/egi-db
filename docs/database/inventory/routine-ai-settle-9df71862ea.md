# ai.settle(ai.jobs,jsonb,uuid,text)

[Home](../../README.md) · [Domain](../../domains/ai.md) · [Contract](../../contracts/ai.md) · [Index](inventory-ai.md)

Record an attributable charge against an existing reservation using verified usage counts.

**routine** · internal · `008_ai`

`(job ai.jobs, usage jsonb, who uuid, note text) → bigint`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:ai.cost(ai.configurations,integer,integer,integer)`](routine-ai-cost-6bed32897e.md)
- Mentions (inferred) · [`table:ai.budget_reservations`](table-ai-budget-reservations.md), [`table:ai.charges`](table-ai-charges.md), [`table:ai.configurations`](table-ai-configurations.md)
- Reads (inferred) · [`table:ai.budget_reservations`](table-ai-budget-reservations.md), [`table:ai.charges`](table-ai-charges.md), [`table:ai.configurations`](table-ai-configurations.md)
- Target of calls (inferred) · [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:api.ai_reconcile(uuid,jsonb,text)`](routine-api-ai-reconcile-e7ac9f17fb.md)
- Writes (inferred) · [`table:ai.budget_periods`](table-ai-budget-periods.md), [`table:ai.charges`](table-ai-charges.md)
