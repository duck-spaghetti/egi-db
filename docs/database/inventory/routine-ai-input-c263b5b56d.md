# ai.input(uuid,uuid,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/ai.md) · [Contract](../../contracts/ai.md) · [Index](inventory-ai.md)

Resolve the authorized assertion text for a requested preparation and acquisition.

**routine** · internal · `008_ai`

`(pid uuid, requester uuid, assertion uuid, config uuid) → TABLE(redacted text, spans int4range[], fingerprint text)`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:ai.mask(text)`](routine-ai-mask-5ef08d5158.md), [`routine:preparation.live(uuid)`](routine-preparation-live-817b6653a9.md), [`routine:sources.available(uuid)`](routine-sources-available-93ca378010.md)
- Reads (inferred) · [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.source_admissions`](table-access-source-admissions.md), [`table:ai.settings`](table-ai-settings.md), [`table:preparation.acquisition_links`](table-preparation-acquisition-links.md), [`table:preparation.assertions`](table-preparation-assertions.md), [`table:preparation.locators`](table-preparation-locators.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.processing_runs`](table-preparation-processing-runs.md), [`table:preparation.record_versions`](table-preparation-record-versions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md)
- Target of calls (inferred) · [`routine:ai.eligible(ai.jobs)`](routine-ai-eligible-d86212f88a.md), [`routine:api.ai_request(uuid,uuid,uuid)`](routine-api-ai-request-d5a54343f0.md)
