# api.ai_configure(uuid,text,text,jsonb,boolean)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Install and select reviewed token ceilings and rates against the previous configuration.

**routine** · planned · `008_ai`

`(p_expected uuid, p_version text, p_model text, p_limits jsonb, p_enabled boolean) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_maintenance EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md)
- Reads (inferred) · [`table:ai.settings`](table-ai-settings.md)
- Writes (inferred) · [`table:ai.configurations`](table-ai-configurations.md), [`table:ai.events`](table-ai-events.md), [`table:ai.settings`](table-ai-settings.md)
