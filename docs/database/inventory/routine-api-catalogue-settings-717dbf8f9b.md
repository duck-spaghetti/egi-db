# api.catalogue_settings(uuid,bigint,text[],jsonb,uuid[],text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-api.md)

Replace the pinned language, vocabulary and territory choices against a working revision.

**routine** · planned · `009_catalogue`

`(p_catalogue uuid, p_expected bigint, p_languages text[], p_axes jsonb, p_territories uuid[], p_reason text) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:cards.elements(jsonb,integer)`](routine-cards-elements-7875d88ecd.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.coverage(uuid,uuid,uuid[])`](routine-catalogue-coverage-486cb13057.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md)
- Reads (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.taxonomy_adoptions`](table-catalogue-taxonomy-adoptions.md)
- Writes (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.configurations`](table-catalogue-configurations.md), [`table:catalogue.language_priorities`](table-catalogue-language-priorities.md), [`table:catalogue.taxonomy_adoptions`](table-catalogue-taxonomy-adoptions.md)
