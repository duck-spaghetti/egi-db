# taxonomy.terms

[Home](../../README.md) · [Domain](../../domains/taxonomy.md) · [Contract](../../contracts/references.md) · [Index](inventory-taxonomy.md)

Stable concept code within one axis.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep adopted vocabulary versions and referenced assignments.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `term_id` | `uuid` | no | gen_random_uuid() | Stable term identifier within an axis. |
| `axis_id` | `uuid` | no |  | Exact classification dimension within a vocabulary. |
| `code` | `text` | no |  | Stable machine-readable code in this scope. |

## Keys and rules

- `terms_axis_id_code_key` · `UNIQUE (axis_id, code)`
- `terms_axis_id_fkey` · `FOREIGN KEY (axis_id) REFERENCES taxonomy.axes(axis_id)`
  - 0..many children to 1 parent · [`table:taxonomy.axes`](table-taxonomy-axes.md)
- `terms_axis_id_term_id_key` · `UNIQUE (axis_id, term_id)`
- `terms_code_check` · `CHECK (access.has_text(code))`
- `terms_pkey` · `PRIMARY KEY (term_id)`
- `terms_axis_id_code_key` · `CREATE UNIQUE INDEX terms_axis_id_code_key ON taxonomy.terms USING btree (axis_id, code)`
- `terms_axis_id_term_id_key` · `CREATE UNIQUE INDEX terms_axis_id_term_id_key ON taxonomy.terms USING btree (axis_id, term_id)`
- `terms_pkey` · `CREATE UNIQUE INDEX terms_pkey ON taxonomy.terms USING btree (term_id)`

## Connections

- Target of reads (inferred) · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md), [`routine:api.vocabulary_terms(uuid,uuid,text,date,integer,integer)`](routine-api-vocabulary-terms-7f1d98451b.md), [`routine:catalogue.taxonomy(jsonb,uuid)`](routine-catalogue-taxonomy-e81e7a8d28.md)
- Target of references (catalogue) · [`constraint:taxonomy.term_revisions.term_revisions_axis_id_term_id_fkey`](table-taxonomy-term-revisions.md)
- Target of writes (inferred) · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)
