# api.register_language(text,text,text,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Register a language name and writing direction without replacing an earlier definition.

**routine** · planned · `005_references`

`(p_code text, p_native text, p_english text, p_direction text) → text`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md)
- Reads (inferred) · [`table:i18n.languages`](table-i18n-languages.md)
- Writes (inferred) · [`table:i18n.languages`](table-i18n-languages.md)
