# i18n.translations

[Home](../../README.md) · [Domain](../../domains/i18n.md) · [Contract](../../contracts/references.md) · [Index](inventory-i18n.md)

A human or machine candidate for an exact original in one catalogue.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Retain the original text. Obsolete translations cannot silently replace a new source.

A candidate text remains private until reviewed, published and selected for the destination.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `translation_id` | `uuid` | no | gen_random_uuid() | Exact proposed wording in the target language. |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `content_id` | `uuid` | no |  | Original wording identity shared by unchanged revisions of one field. |
| `language` | `text` | no |  | Registered language code for the wording. |
| `translated` | `text` | no |  | Exact proposed translation. |
| `origin` | `text` | no |  | Human, AI or linguistically verified AI wording. Editorial approval alone never changes this class. |
| `model` | `text` | yes |  | Provider model identifier for machine work. Absent for human authorship. |
| `previous_id` | `uuid` | yes |  | Preceding candidate for the same catalogue, original and language. Required for linguistic verification of AI wording. |
| `actor_id` | `uuid` | no |  | Human or registered service actor responsible for this action. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `translation_catalogue` · `FOREIGN KEY (catalogue_id) REFERENCES catalogue.catalogues(catalogue_id) DEFERRABLE INITIALLY DEFERRED`
  - 0..many children to 1 parent · [`table:catalogue.catalogues`](table-catalogue-catalogues.md)
- `translations_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `translations_catalogue_id_content_id_language_previous_id_fkey` · `FOREIGN KEY (catalogue_id, content_id, language, previous_id) REFERENCES i18n.translations(catalogue_id, content_id, language, translation_id)`
  - 0..many children to 0..1 parent · [`table:i18n.translations`](table-i18n-translations.md)
- `translations_catalogue_id_content_id_language_translation_i_key` · `UNIQUE (catalogue_id, content_id, language, translation_id)`
- `translations_check` · `CHECK (((origin <> 'ai_verified'::text) OR (previous_id IS NOT NULL)))`
- `translations_check1` · `CHECK ((((origin = 'human'::text) AND (model IS NULL)) OR ((origin = ANY (ARRAY['ai'::text, 'ai_verified'::text])) AND access.has_text(model))))`
- `translations_content_id_fkey` · `FOREIGN KEY (content_id) REFERENCES i18n.content_units(content_id)`
  - 0..many children to 1 parent · [`table:i18n.content_units`](table-i18n-content-units.md)
- `translations_language_fkey` · `FOREIGN KEY (language) REFERENCES i18n.languages(code)`
  - 0..many children to 1 parent · [`table:i18n.languages`](table-i18n-languages.md)
- `translations_origin_check` · `CHECK ((origin = ANY (ARRAY['human'::text, 'ai'::text, 'ai_verified'::text])))`
- `translations_pkey` · `PRIMARY KEY (translation_id)`
- `translations_reason_check` · `CHECK (access.has_text(reason))`
- `translations_translated_check` · `CHECK (access.has_text(translated))`
- `translations_catalogue_id_content_id_language_translation_i_key` · `CREATE UNIQUE INDEX translations_catalogue_id_content_id_language_translation_i_key ON i18n.translations USING btree (catalogue_id, content_id, language, translation_id)`
- `translations_pkey` · `CREATE UNIQUE INDEX translations_pkey ON i18n.translations USING btree (translation_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON i18n.translations FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.translation_propose(uuid,uuid,text,text,text,text,text,uuid)`](routine-api-translation-propose-84ada4752a.md), [`routine:api.translation_publish(uuid,uuid,uuid,uuid)`](routine-api-translation-publish-27420a46c9.md), [`routine:api.translation_review(uuid,uuid,boolean,text)`](routine-api-translation-review-e5cb9bb2ca.md), [`routine:api.translation_worklist(uuid,text,integer,integer)`](routine-api-translation-worklist-7582d229b7.md)
- Write · [`routine:api.translation_propose(uuid,uuid,text,text,text,text,text,uuid)`](routine-api-translation-propose-84ada4752a.md)

## Connections

- Target of mentions (inferred) · [`routine:api.translation_publish(uuid,uuid,uuid,uuid)`](routine-api-translation-publish-27420a46c9.md)
- Target of reads (inferred) · [`routine:api.translation_propose(uuid,uuid,text,text,text,text,text,uuid)`](routine-api-translation-propose-84ada4752a.md), [`routine:api.translation_publish(uuid,uuid,uuid,uuid)`](routine-api-translation-publish-27420a46c9.md), [`routine:api.translation_review(uuid,uuid,boolean,text)`](routine-api-translation-review-e5cb9bb2ca.md), [`routine:api.translation_worklist(uuid,text,integer,integer)`](routine-api-translation-worklist-7582d229b7.md), [`routine:i18n.resolve(uuid,uuid,text,uuid)`](routine-i18n-resolve-0544ae124f.md)
- Target of references (catalogue) · [`constraint:i18n.translation_publications.translation_publications_catalogue_id_content_id_language__fkey`](table-i18n-translation-publications.md), [`constraint:i18n.translation_reviews.translation_reviews_translation_id_fkey`](table-i18n-translation-reviews.md), [`constraint:i18n.translations.translations_catalogue_id_content_id_language_previous_id_fkey`](table-i18n-translations.md)
- Target of writes (inferred) · [`routine:api.translation_propose(uuid,uuid,text,text,text,text,text,uuid)`](routine-api-translation-propose-84ada4752a.md)
