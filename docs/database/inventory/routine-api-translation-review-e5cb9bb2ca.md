# api.translation_review(uuid,uuid,boolean,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Approve or refuse one exact candidate with attribution.

**routine** · planned · `005_references`

`(p_catalogue uuid, p_translation uuid, p_approved boolean, p_reason text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:i18n.require_target(uuid,uuid)`](routine-i18n-require-target-453b73cc41.md)
- Reads (inferred) · [`table:i18n.translations`](table-i18n-translations.md)
- Writes (inferred) · [`table:i18n.translation_reviews`](table-i18n-translation-reviews.md)
