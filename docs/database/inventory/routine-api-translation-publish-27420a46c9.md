# api.translation_publish(uuid,uuid,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Advance the approved translation pointer after review and a version check.

**routine** · planned · `005_references`

`(p_catalogue uuid, p_translation uuid, p_review uuid, p_expected uuid) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:i18n.require_target(uuid,uuid)`](routine-i18n-require-target-453b73cc41.md)
- Mentions (inferred) · [`table:i18n.translations`](table-i18n-translations.md)
- Reads (inferred) · [`table:i18n.translation_heads`](table-i18n-translation-heads.md), [`table:i18n.translation_reviews`](table-i18n-translation-reviews.md), [`table:i18n.translations`](table-i18n-translations.md)
- Writes (inferred) · [`table:i18n.translation_heads`](table-i18n-translation-heads.md), [`table:i18n.translation_publications`](table-i18n-translation-publications.md)
