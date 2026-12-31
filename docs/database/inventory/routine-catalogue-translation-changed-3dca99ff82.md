# catalogue.translation_changed()

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Mark private preview state stale after an applicable translation change.

**routine** · internal · `011_publication`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md)
- Reads (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:i18n.translation_publications`](table-i18n-translation-publications.md)
- Target of invokes (catalogue) · [`trigger:i18n.translation_heads.preview_translation`](table-i18n-translation-heads.md)
