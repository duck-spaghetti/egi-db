# i18n.resolve(uuid,uuid,text,uuid)

[Home](../../README.md) · [Domain](../../domains/i18n.md) · [Contract](../../contracts/references.md) · [Index](inventory-i18n.md)

Resolve a selected translation or use the original text as a safe fallback.

**routine** · internal · `005_references`

`(scope uuid, unit uuid, requested text, pin uuid) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:i18n.content_units`](table-i18n-content-units.md), [`table:i18n.languages`](table-i18n-languages.md), [`table:i18n.translation_publications`](table-i18n-translation-publications.md), [`table:i18n.translations`](table-i18n-translations.md)
- Target of calls (inferred) · [`routine:api.translation_worklist(uuid,text,integer,integer)`](routine-api-translation-worklist-7582d229b7.md), [`routine:catalogue.taxonomy(jsonb,uuid)`](routine-catalogue-taxonomy-e81e7a8d28.md), [`routine:catalogue.wording(jsonb,uuid)`](routine-catalogue-wording-2f9b14112b.md)
