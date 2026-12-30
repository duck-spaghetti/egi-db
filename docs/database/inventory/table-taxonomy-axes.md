# taxonomy.axes

[Home](../../README.md) · [Domain](../../domains/taxonomy.md) · [Contract](../../contracts/references.md) · [Index](inventory-taxonomy.md)

One dimension within a vocabulary.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep adopted vocabulary versions and referenced assignments.

Review source mappings privately. Expose eligible labels through selected releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `axis_id` | `uuid` | no | gen_random_uuid() | Exact classification dimension within a vocabulary. |
| `vocabulary_id` | `uuid` | no |  | Stable vocabulary identity across releases. |
| `code` | `text` | no |  | Stable machine-readable code in this scope. |

## Keys and rules

- `axes_code_check` · `CHECK (access.has_text(code))`
- `axes_pkey` · `PRIMARY KEY (axis_id)`
- `axes_vocabulary_id_code_key` · `UNIQUE (vocabulary_id, code)`
- `axes_vocabulary_id_fkey` · `FOREIGN KEY (vocabulary_id) REFERENCES taxonomy.vocabularies(vocabulary_id)`
  - 0..many children to 1 parent · [`table:taxonomy.vocabularies`](table-taxonomy-vocabularies.md)
- `axes_pkey` · `CREATE UNIQUE INDEX axes_pkey ON taxonomy.axes USING btree (axis_id)`
- `axes_vocabulary_id_code_key` · `CREATE UNIQUE INDEX axes_vocabulary_id_code_key ON taxonomy.axes USING btree (vocabulary_id, code)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.vocabulary_axes(uuid)`](routine-api-vocabulary-axes-1b69039e0e.md), [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)
- Write · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)

## Connections

- Target of reads (inferred) · [`routine:api.vocabulary_axes(uuid)`](routine-api-vocabulary-axes-1b69039e0e.md), [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md), [`routine:catalogue.taxonomy(jsonb,uuid)`](routine-catalogue-taxonomy-e81e7a8d28.md)
- Target of references (catalogue) · [`constraint:taxonomy.release_axes.release_axes_axis_id_fkey`](table-taxonomy-release-axes.md), [`constraint:taxonomy.terms.terms_axis_id_fkey`](table-taxonomy-terms.md)
- Target of writes (inferred) · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)
