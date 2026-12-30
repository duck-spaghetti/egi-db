# api.adoption_preview(uuid,uuid,integer,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-api.md)

Inspect one selected comparison page including proposed changes and unresolved pairs.

**routine** · planned · `009_catalogue`

`(p_catalogue uuid, p_adoption uuid, p_limit integer DEFAULT 100, p_offset integer DEFAULT 0) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.input_access(uuid,uuid,boolean)`](routine-catalogue-input-access-921899d9c9.md), [`routine:catalogue.stage_result(catalogue.adoptions)`](routine-catalogue-stage-result-b4619e3647.md)
- Mentions (inferred) · [`table:catalogue.adoptions`](table-catalogue-adoptions.md)
- Reads (inferred) · [`table:catalogue.adoption_members`](table-catalogue-adoption-members.md), [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.match_candidates`](table-catalogue-match-candidates.md)
