# api.ai_select(uuid,uuid,uuid,text,uuid,text,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Explicitly select a suggestion as held private work and retain existing values.

**routine** · planned · `008_ai`

`(p_preparation uuid, p_request uuid, p_proposal uuid, p_key text, p_expected uuid, p_language text, p_reason text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:ai.eligible(ai.jobs)`](routine-ai-eligible-d86212f88a.md), [`routine:preparation.assertion_source(uuid,uuid,boolean)`](routine-preparation-assertion-source-d46a87c09e.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.body(uuid)`](routine-preparation-body-06dcf5dcb1.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md), [`routine:preparation.remember(uuid,uuid,uuid,text,jsonb,jsonb)`](routine-preparation-remember-174abfce36.md), [`routine:preparation.replayed(uuid,uuid,uuid,text,jsonb)`](routine-preparation-replayed-bbf173ab35.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
- Mentions (inferred) · [`table:ai.jobs`](table-ai-jobs.md), [`table:preparation.proposals`](table-preparation-proposals.md)
- Reads (inferred) · [`table:ai.jobs`](table-ai-jobs.md), [`table:cards.value_decisions`](table-cards-value-decisions.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.proposals`](table-preparation-proposals.md)
