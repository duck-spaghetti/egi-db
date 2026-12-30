# catalogue.wording(jsonb,uuid)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/readers.md) · [Index](inventory-catalogue.md)

Choose language-specific field values using the applicable translation pins and source fallback.

**routine** · internal · `012_readers`

`(ctx jsonb, rev uuid) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:i18n.resolve(uuid,uuid,text,uuid)`](routine-i18n-resolve-0544ae124f.md)
- Reads (inferred) · [`table:catalogue.release_translations`](table-catalogue-release-translations.md), [`table:i18n.revision_content_links`](table-i18n-revision-content-links.md), [`table:i18n.translation_heads`](table-i18n-translation-heads.md)
- Target of calls (inferred) · [`routine:catalogue.label(jsonb,uuid,text)`](routine-catalogue-label-4dfc391226.md), [`routine:catalogue.organizations(jsonb,uuid)`](routine-catalogue-organizations-98c68d567b.md), [`routine:catalogue.present(jsonb,uuid,uuid,uuid,uuid,uuid[],text)`](routine-catalogue-present-1058ad23a2.md), [`routine:hsds.project(jsonb,text,uuid,uuid,uuid,uuid)`](routine-hsds-project-16f1207555.md)
