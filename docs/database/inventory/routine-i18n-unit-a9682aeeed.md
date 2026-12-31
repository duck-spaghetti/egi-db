# i18n.unit(uuid,text,text,text)

[Home](../../README.md) · [Domain](../../domains/i18n.md) · [Contract](../../contracts/references.md) · [Index](inventory-i18n.md)

Retain a language-tagged text version for an entity and field path.

**routine** · internal · `005_references`

`(entity uuid, path text, lang text, value text) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md)
- Reads (inferred) · [`table:i18n.content_units`](table-i18n-content-units.md)
- Target of calls (inferred) · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md), [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md)
- Writes (inferred) · [`table:i18n.content_units`](table-i18n-content-units.md)
