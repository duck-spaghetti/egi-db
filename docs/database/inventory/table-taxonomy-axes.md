# taxonomy.axes

[Home](../../README.md) · [Domain](../../domains/taxonomy.md) · [Contract](../../contracts/references.md) · [Index](inventory-taxonomy.md)

One dimension within a vocabulary.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep adopted vocabulary versions and referenced assignments.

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

## Connections

- Target of reads (inferred) · [`routine:api.vocabulary_axes(uuid)`](routine-api-vocabulary-axes-1b69039e0e.md), [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md), [`routine:catalogue.taxonomy(jsonb,uuid)`](routine-catalogue-taxonomy-e81e7a8d28.md)
- Target of references (catalogue) · [`constraint:taxonomy.release_axes.release_axes_axis_id_fkey`](table-taxonomy-release-axes.md), [`constraint:taxonomy.terms.terms_axis_id_fkey`](table-taxonomy-terms.md)
- Target of writes (inferred) · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)
