# api.ai_budget()

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Report the current UTC month totals and selected non-secret configuration.

**routine** · planned · `008_ai`

`() → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_maintenance EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md)
- Reads (inferred) · [`table:ai.budget_periods`](table-ai-budget-periods.md), [`table:ai.configurations`](table-ai-configurations.md), [`table:ai.settings`](table-ai-settings.md)
