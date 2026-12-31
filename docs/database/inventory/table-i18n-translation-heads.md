# i18n.translation_heads

[Home](../../README.md) · [Domain](../../domains/i18n.md) · [Contract](../../contracts/references.md) · [Index](inventory-i18n.md)

Current approved wording per catalogue, original text and target language.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Retain the original text. Obsolete translations cannot silently replace a new source.

A candidate text remains private until reviewed, published and selected for the destination.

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

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.translation_publish(uuid,uuid,uuid,uuid)`](routine-api-translation-publish-27420a46c9.md), [`routine:api.translation_worklist(uuid,text,integer,integer)`](routine-api-translation-worklist-7582d229b7.md)
- Write · [`routine:api.translation_publish(uuid,uuid,uuid,uuid)`](routine-api-translation-publish-27420a46c9.md)

## Connections

- Target of reads (inferred) · [`routine:api.translation_publish(uuid,uuid,uuid,uuid)`](routine-api-translation-publish-27420a46c9.md), [`routine:api.translation_worklist(uuid,text,integer,integer)`](routine-api-translation-worklist-7582d229b7.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md), [`routine:catalogue.taxonomy(jsonb,uuid)`](routine-catalogue-taxonomy-e81e7a8d28.md), [`routine:catalogue.wording(jsonb,uuid)`](routine-catalogue-wording-2f9b14112b.md)
- Target of writes (inferred) · [`routine:api.translation_publish(uuid,uuid,uuid,uuid)`](routine-api-translation-publish-27420a46c9.md)
