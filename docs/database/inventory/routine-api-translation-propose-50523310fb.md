# api.translation_propose(uuid,uuid,text,text,text,text,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Record a human or AI wording for the currently selected original.

**routine** · planned · `005_references`

`(p_catalogue uuid, p_content uuid, p_language text, p_text text, p_origin text, p_model text, p_reason text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:i18n.require_target(uuid,uuid)`](routine-i18n-require-target-453b73cc41.md)
- Reads (inferred) · [`table:i18n.content_units`](table-i18n-content-units.md)
- Writes (inferred) · [`table:i18n.translations`](table-i18n-translations.md)
