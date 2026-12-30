# api.ai_read(uuid,uuid,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Show workspace job state and eligible proposals without worker credentials.

**routine** · planned · `008_ai`

`(p_preparation uuid, p_job uuid DEFAULT NULL::uuid, p_limit integer DEFAULT 100) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:ai.eligible(ai.jobs)`](routine-ai-eligible-d86212f88a.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md)
- Mentions (inferred) · [`table:ai.jobs`](table-ai-jobs.md)
- Reads (inferred) · [`table:ai.charges`](table-ai-charges.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:preparation.assertions`](table-preparation-assertions.md), [`table:preparation.locators`](table-preparation-locators.md), [`table:preparation.proposals`](table-preparation-proposals.md), [`table:sources.acquisitions`](table-sources-acquisitions.md)
