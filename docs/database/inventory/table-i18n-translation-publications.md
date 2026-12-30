# i18n.translation_publications

[Home](../../README.md) · [Domain](../../domains/i18n.md) · [Contract](../../contracts/references.md) · [Index](inventory-i18n.md)

Approved wording eligible for the next frozen catalogue selection.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Retain the original text. Obsolete translations cannot silently replace a new source.

A candidate text remains private until reviewed, published and selected for the destination.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `publication_id` | `uuid` | no | gen_random_uuid() | Approved translation publication, independent of catalogue activation. |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `content_id` | `uuid` | no |  | Original wording identity shared by unchanged revisions of one field. |
| `language` | `text` | no |  | Registered language code for the wording. |
| `translation_id` | `uuid` | no |  | Exact proposed wording in the target language. |
| `review_id` | `uuid` | no |  | Decision identifier binding a review to an exact candidate. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `translation_publications_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `translation_publications_catalogue_id_content_id_language__fkey` · `FOREIGN KEY (catalogue_id, content_id, language, translation_id) REFERENCES i18n.translations(catalogue_id, content_id, language, translation_id)`
  - 0..1 children to 1 parent · [`table:i18n.translations`](table-i18n-translations.md)
- `translation_publications_catalogue_id_content_id_language_p_key` · `UNIQUE (catalogue_id, content_id, language, publication_id)`
- `translation_publications_pkey` · `PRIMARY KEY (publication_id)`
- `translation_publications_review_id_translation_id_fkey` · `FOREIGN KEY (review_id, translation_id) REFERENCES i18n.translation_reviews(review_id, translation_id)`
  - 0..1 children to 1 parent · [`table:i18n.translation_reviews`](table-i18n-translation-reviews.md)
- `translation_publications_translation_id_key` · `UNIQUE (translation_id)`
- `translation_publications_catalogue_id_content_id_language_p_key` · `CREATE UNIQUE INDEX translation_publications_catalogue_id_content_id_language_p_key ON i18n.translation_publications USING btree (catalogue_id, content_id, language, publication_id)`
- `translation_publications_pkey` · `CREATE UNIQUE INDEX translation_publications_pkey ON i18n.translation_publications USING btree (publication_id)`
- `translation_publications_translation_id_key` · `CREATE UNIQUE INDEX translation_publications_translation_id_key ON i18n.translation_publications USING btree (translation_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON i18n.translation_publications FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.translation_publish(uuid,uuid,uuid,uuid)`](routine-api-translation-publish-27420a46c9.md), [`routine:api.translation_worklist(uuid,text,integer,integer)`](routine-api-translation-worklist-7582d229b7.md)
- Write · [`routine:api.translation_publish(uuid,uuid,uuid,uuid)`](routine-api-translation-publish-27420a46c9.md)

## Connections

- Target of reads (inferred) · [`routine:catalogue.translation_changed()`](routine-catalogue-translation-changed-3dca99ff82.md), [`routine:i18n.resolve(uuid,uuid,text,uuid)`](routine-i18n-resolve-0544ae124f.md)
- Target of references (catalogue) · [`constraint:catalogue.release_translations.release_translations_catalogue_id_content_id_language_publ_fkey`](table-catalogue-release-translations.md), [`constraint:i18n.translation_heads.translation_heads_catalogue_id_content_id_language_publica_fkey`](table-i18n-translation-heads.md)
- Target of writes (inferred) · [`routine:api.translation_publish(uuid,uuid,uuid,uuid)`](routine-api-translation-publish-27420a46c9.md)
