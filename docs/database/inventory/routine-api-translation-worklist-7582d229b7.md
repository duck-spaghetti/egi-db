# api.translation_worklist(uuid,text,integer,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Inspect current original fields, proposals and fallback by catalogue and language.

**routine** · planned · `005_references`

`(p_catalogue uuid, p_language text, p_limit integer DEFAULT 100, p_offset integer DEFAULT 0) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:i18n.resolve(uuid,uuid,text,uuid)`](routine-i18n-resolve-0544ae124f.md)
- Reads (inferred) · [`table:i18n.content_units`](table-i18n-content-units.md), [`table:i18n.languages`](table-i18n-languages.md), [`table:i18n.translation_heads`](table-i18n-translation-heads.md), [`table:i18n.translation_reviews`](table-i18n-translation-reviews.md), [`table:i18n.translation_update_requests`](table-i18n-translation-update-requests.md), [`table:i18n.translations`](table-i18n-translations.md)
