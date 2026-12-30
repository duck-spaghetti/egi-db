# api.ai_request(uuid,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Queue a verified public passage or reuse an identical eligible job.

**routine** · planned · `008_ai`

`(p_preparation uuid, p_assertion uuid, p_request uuid) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md), [`routine:preparation.assertion_source(uuid,uuid,boolean)`](routine-preparation-assertion-source-d46a87c09e.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md)
- Mentions (inferred) · [`table:ai.requests`](table-ai-requests.md)
- Reads (inferred) · [`table:ai.jobs`](table-ai-jobs.md), [`table:ai.requests`](table-ai-requests.md), [`table:ai.settings`](table-ai-settings.md)
- Writes (inferred) · [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:ai.requests`](table-ai-requests.md)
