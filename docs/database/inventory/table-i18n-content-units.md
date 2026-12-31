# i18n.content_units

[Home](../../README.md) · [Domain](../../domains/i18n.md) · [Contract](../../contracts/references.md) · [Index](inventory-i18n.md)

One exact original in its source language for an entity field or a term label.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Retain the original text. Obsolete translations cannot silently replace a new source.

A candidate text remains private until reviewed, published and selected for the destination.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `content_id` | `uuid` | no | gen_random_uuid() | Original wording identity shared by unchanged revisions of one field. |
| `entity_id` | `uuid` | yes |  | Stable typed entity independently of its revision. Null for a term label. |
| `term_id` | `uuid` | yes |  | Stable vocabulary term. Null for entity text. Exactly one of term_id and entity_id identifies the original. |
| `field` | `text` | no |  | Field path within the described entity. |
| `language` | `text` | no |  | Registered language code for the wording. |
| `original` | `text` | no |  | Untranslated original field value. |
| `digest` | `text` | no |  | SHA-256 of canonical JSONB text in UTF-8. |

## Keys and rules

- `content_units_check` · `CHECK (((num_nonnulls(entity_id, term_id) = 1) AND ((field = 'term_label'::text) = (term_id IS NOT NULL))))`
- `content_units_field_check` · `CHECK (access.has_text(field))`
- `content_units_language_fkey` · `FOREIGN KEY (language) REFERENCES i18n.languages(code)`
  - 0..many children to 1 parent · [`table:i18n.languages`](table-i18n-languages.md)
- `content_units_original_check` · `CHECK (access.has_text(original))`
- `content_units_pkey` · `PRIMARY KEY (content_id)`
- `content_units_term_id_fkey` · `FOREIGN KEY (term_id) REFERENCES taxonomy.terms(term_id)`
  - 0..many children to 0..1 parent · [`table:taxonomy.terms`](table-taxonomy-terms.md)
- `wording_entity` · `FOREIGN KEY (entity_id) REFERENCES cards.entities(entity_id) DEFERRABLE INITIALLY DEFERRED`
  - 0..many children to 0..1 parent · [`table:cards.entities`](table-cards-entities.md)
- `content_units_pkey` · `CREATE UNIQUE INDEX content_units_pkey ON i18n.content_units USING btree (content_id)`
- `one_original` · `CREATE UNIQUE INDEX one_original ON i18n.content_units USING btree (COALESCE(entity_id, term_id), field, language, digest)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON i18n.content_units FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.translation_propose(uuid,uuid,text,text,text,text,text,uuid)`](routine-api-translation-propose-84ada4752a.md), [`routine:api.translation_worklist(uuid,text,integer,integer)`](routine-api-translation-worklist-7582d229b7.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)
- Write · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)

## Connections

- Target of reads (inferred) · [`routine:api.translation_propose(uuid,uuid,text,text,text,text,text,uuid)`](routine-api-translation-propose-84ada4752a.md), [`routine:api.translation_worklist(uuid,text,integer,integer)`](routine-api-translation-worklist-7582d229b7.md), [`routine:i18n.resolve(uuid,uuid,text,uuid)`](routine-i18n-resolve-0544ae124f.md), [`routine:i18n.unit(uuid,text,text,text)`](routine-i18n-unit-a9682aeeed.md)
- Target of references (catalogue) · [`constraint:i18n.revision_content_links.revision_content_links_content_id_fkey`](table-i18n-revision-content-links.md), [`constraint:i18n.translation_update_requests.translation_update_requests_content_id_fkey`](table-i18n-translation-update-requests.md), [`constraint:i18n.translations.translations_content_id_fkey`](table-i18n-translations.md), [`constraint:taxonomy.term_revisions.term_revisions_label_content_id_fkey`](table-taxonomy-term-revisions.md)
- Target of writes (inferred) · [`routine:i18n.unit(uuid,text,text,text)`](routine-i18n-unit-a9682aeeed.md)
