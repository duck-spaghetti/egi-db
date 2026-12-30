# api.preparation_run(uuid,uuid,text,text,jsonb,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Pin a recipe and parameters for an attributed run.

**routine** · planned · `007_preparation`

`(p_preparation uuid, p_request uuid, p_code text, p_version text, p_rules jsonb, p_parameters jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md), [`routine:preparation.remember(uuid,uuid,uuid,text,jsonb,jsonb)`](routine-preparation-remember-174abfce36.md), [`routine:preparation.replayed(uuid,uuid,uuid,text,jsonb)`](routine-preparation-replayed-bbf173ab35.md)
- Reads (inferred) · [`table:preparation.recipe_versions`](table-preparation-recipe-versions.md), [`table:preparation.recipes`](table-preparation-recipes.md)
- Writes (inferred) · [`table:preparation.processing_runs`](table-preparation-processing-runs.md), [`table:preparation.recipe_versions`](table-preparation-recipe-versions.md), [`table:preparation.recipes`](table-preparation-recipes.md)
