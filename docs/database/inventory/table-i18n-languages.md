# i18n.languages

[Home](../../README.md) · [Domain](../../domains/i18n.md) · [Contract](../../contracts/references.md) · [Index](inventory-i18n.md)

Available language and writing direction, separate from service delivery.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Retain the original text. Obsolete translations cannot silently replace a new source.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `code` | `text` | no |  | Stable machine-readable code in this scope. |
| `native_name` | `text` | no |  | Language name in its own script. |
| `english_name` | `text` | no |  | Language name in English. |
| `direction` | `text` | no |  | Reading direction for displaying the resolved text. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |

## Keys and rules

- `languages_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `languages_code_check` · `CHECK (((code ~ '^[a-z]{2,3}(-[A-Za-z0-9]{2,8})*$'::text) AND (length(code) <= 35)))`
- `languages_direction_check` · `CHECK ((direction = ANY (ARRAY['ltr'::text, 'rtl'::text])))`
- `languages_english_name_check` · `CHECK (access.has_text(english_name))`
- `languages_native_name_check` · `CHECK (access.has_text(native_name))`
- `languages_pkey` · `PRIMARY KEY (code)`
- `languages_pkey` · `CREATE UNIQUE INDEX languages_pkey ON i18n.languages USING btree (code)`

## Connections

- Target of reads (inferred) · [`routine:api.languages()`](routine-api-languages-dd0e72b378.md), [`routine:api.register_language(text,text,text,text)`](routine-api-register-language-8b6d59dd8b.md), [`routine:api.translation_worklist(uuid,text,integer,integer)`](routine-api-translation-worklist-7582d229b7.md), [`routine:i18n.resolve(uuid,uuid,text,uuid)`](routine-i18n-resolve-0544ae124f.md)
- Target of references (catalogue) · [`constraint:cards.entity_revisions.entity_revisions_original_language_fkey`](table-cards-entity-revisions.md), [`constraint:cards.service_languages.service_languages_language_fkey`](table-cards-service-languages.md), [`constraint:catalogue.language_priorities.language_priorities_language_fkey`](table-catalogue-language-priorities.md), [`constraint:i18n.content_units.content_units_language_fkey`](table-i18n-content-units.md), [`constraint:i18n.translations.translations_language_fkey`](table-i18n-translations.md)
- Target of writes (inferred) · [`routine:api.register_language(text,text,text,text)`](routine-api-register-language-8b6d59dd8b.md)
