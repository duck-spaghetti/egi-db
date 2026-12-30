# i18n.content_units

[Home](../../README.md) · [Domain](../../domains/i18n.md) · [Contract](../../contracts/references.md) · [Index](inventory-i18n.md)

One original version of a field in one language for one entity.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Retain the original text. Obsolete translations cannot silently replace a new source.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `content_id` | `uuid` | no | gen_random_uuid() | Original wording identity shared by unchanged revisions of one field. |
| `entity_id` | `uuid` | no |  | Stable typed entity, independent of the selected revision. |
| `field` | `text` | no |  | Field path within the described entity. |
| `language` | `text` | no |  | Registered language code for the wording. |
| `original` | `text` | no |  | Untranslated original field value. |
| `digest` | `text` | no |  | SHA-256 of canonical JSONB text in UTF-8. |

## Keys and rules

- `content_units_entity_id_field_language_digest_key` · `UNIQUE (entity_id, field, language, digest)`
- `content_units_field_check` · `CHECK (access.has_text(field))`
- `content_units_language_fkey` · `FOREIGN KEY (language) REFERENCES i18n.languages(code)`
  - 0..many children to 1 parent · [`table:i18n.languages`](table-i18n-languages.md)
- `content_units_original_check` · `CHECK (access.has_text(original))`
- `content_units_pkey` · `PRIMARY KEY (content_id)`
- `wording_entity` · `FOREIGN KEY (entity_id) REFERENCES cards.entities(entity_id) DEFERRABLE INITIALLY DEFERRED`
  - 0..many children to 1 parent · [`table:cards.entities`](table-cards-entities.md)
- `content_units_entity_id_field_language_digest_key` · `CREATE UNIQUE INDEX content_units_entity_id_field_language_digest_key ON i18n.content_units USING btree (entity_id, field, language, digest)`
- `content_units_pkey` · `CREATE UNIQUE INDEX content_units_pkey ON i18n.content_units USING btree (content_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON i18n.content_units FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of reads (inferred) · [`routine:api.translation_propose(uuid,uuid,text,text,text,text,text)`](routine-api-translation-propose-50523310fb.md), [`routine:api.translation_worklist(uuid,text,integer,integer)`](routine-api-translation-worklist-7582d229b7.md), [`routine:i18n.resolve(uuid,uuid,text,uuid)`](routine-i18n-resolve-0544ae124f.md), [`routine:i18n.unit(uuid,text,text,text)`](routine-i18n-unit-a9682aeeed.md)
- Target of references (catalogue) · [`constraint:i18n.revision_content_links.revision_content_links_content_id_fkey`](table-i18n-revision-content-links.md), [`constraint:i18n.translation_update_requests.translation_update_requests_content_id_fkey`](table-i18n-translation-update-requests.md), [`constraint:i18n.translations.translations_content_id_fkey`](table-i18n-translations.md)
- Target of writes (inferred) · [`routine:i18n.unit(uuid,text,text,text)`](routine-i18n-unit-a9682aeeed.md)
