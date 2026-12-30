# api.catalogue_overview(uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-api.md)

Show the authorized working selection, coverage, priorities, permissions-filtered inputs and counters.

**routine** · planned · `009_catalogue`

`(p_catalogue uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.stage_result(catalogue.adoptions)`](routine-catalogue-stage-result-b4619e3647.md)
- Reads (inferred) · [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.language_priorities`](table-catalogue-language-priorities.md), [`table:catalogue.taxonomy_adoptions`](table-catalogue-taxonomy-adoptions.md), [`table:catalogue.territories`](table-catalogue-territories.md)
