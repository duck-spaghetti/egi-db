# api.preparation_inputs(uuid,uuid,integer,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Inspect authorized acquisitions and runs or exact observations and proposals.

**routine** · planned · `007_preparation`

`(p_preparation uuid, p_run uuid DEFAULT NULL::uuid, p_limit integer DEFAULT 100, p_offset integer DEFAULT 0) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md), [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:sources.available(uuid)`](routine-sources-available-93ca378010.md)
- Reads (inferred) · [`table:preparation.acquisition_links`](table-preparation-acquisition-links.md), [`table:preparation.assertions`](table-preparation-assertions.md), [`table:preparation.interpretations`](table-preparation-interpretations.md), [`table:preparation.locators`](table-preparation-locators.md), [`table:preparation.normalized_subjects`](table-preparation-normalized-subjects.md), [`table:preparation.processing_runs`](table-preparation-processing-runs.md), [`table:preparation.proposals`](table-preparation-proposals.md), [`table:preparation.recipe_versions`](table-preparation-recipe-versions.md), [`table:preparation.recipes`](table-preparation-recipes.md), [`table:preparation.record_versions`](table-preparation-record-versions.md), [`table:preparation.records`](table-preparation-records.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.extractions`](table-sources-extractions.md)
