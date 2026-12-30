# i18n.translation_heads

[Home](../../README.md) · [Domain](../../domains/i18n.md) · [Contract](../../contracts/references.md) · [Index](inventory-i18n.md)

Current approved wording per catalogue, original text and target language.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Retain the original text. Obsolete translations cannot silently replace a new source.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `content_id` | `uuid` | no |  | Original wording identity shared by unchanged revisions of one field. |
| `language` | `text` | no |  | Registered language code for the wording. |
| `publication_id` | `uuid` | no |  | Approved translation publication, independent of catalogue activation. |

## Keys and rules

- `translation_heads_catalogue_id_content_id_language_publica_fkey` · `FOREIGN KEY (catalogue_id, content_id, language, publication_id) REFERENCES i18n.translation_publications(catalogue_id, content_id, language, publication_id)`
  - 0..1 children to 1 parent · [`table:i18n.translation_publications`](table-i18n-translation-publications.md)
- `translation_heads_pkey` · `PRIMARY KEY (catalogue_id, content_id, language)`
- `translation_heads_pkey` · `CREATE UNIQUE INDEX translation_heads_pkey ON i18n.translation_heads USING btree (catalogue_id, content_id, language)`
- `preview_translation` · `CREATE TRIGGER preview_translation AFTER INSERT OR UPDATE ON i18n.translation_heads FOR EACH ROW EXECUTE FUNCTION catalogue.translation_changed()`
  - [`routine:catalogue.translation_changed()`](routine-catalogue-translation-changed-3dca99ff82.md)

## Connections

- Target of reads (inferred) · [`routine:api.translation_publish(uuid,uuid,uuid,uuid)`](routine-api-translation-publish-27420a46c9.md), [`routine:api.translation_worklist(uuid,text,integer,integer)`](routine-api-translation-worklist-7582d229b7.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md), [`routine:catalogue.wording(jsonb,uuid)`](routine-catalogue-wording-2f9b14112b.md)
- Target of writes (inferred) · [`routine:api.translation_publish(uuid,uuid,uuid,uuid)`](routine-api-translation-publish-27420a46c9.md)
