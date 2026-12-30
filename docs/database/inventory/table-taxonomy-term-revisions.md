# taxonomy.term_revisions

[Home](../../README.md) · [Domain](../../domains/taxonomy.md) · [Contract](../../contracts/references.md) · [Index](inventory-taxonomy.md)

One term definition and effective interval in a release.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep adopted vocabulary versions and referenced assignments.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `release_id` | `uuid` | no |  | Immutable vocabulary edition. |
| `axis_id` | `uuid` | no |  | Exact classification dimension within a vocabulary. |
| `term_id` | `uuid` | no |  | Stable term identifier within an axis. |
| `label` | `text` | no |  | Human-readable label as supplied. |
| `definition` | `text` | yes |  | Optional definition of the term in this edition. |
| `valid_from` | `date` | yes |  | Inclusive first effective date. Null for an open start. |
| `valid_to` | `date` | yes |  | Exclusive upper date. Null for an open end. |

## Keys and rules

- `term_revisions_axis_id_term_id_fkey` · `FOREIGN KEY (axis_id, term_id) REFERENCES taxonomy.terms(axis_id, term_id)`
  - 0..many children to 1 parent · [`table:taxonomy.terms`](table-taxonomy-terms.md)
- `term_revisions_check` · `CHECK (((valid_to IS NULL) OR (valid_from IS NULL) OR (valid_from < valid_to)))`
- `term_revisions_label_check` · `CHECK (access.has_text(label))`
- `term_revisions_pkey` · `PRIMARY KEY (release_id, axis_id, term_id)`
- `term_revisions_release_id_axis_id_fkey` · `FOREIGN KEY (release_id, axis_id) REFERENCES taxonomy.release_axes(release_id, axis_id)`
  - 0..many children to 1 parent · [`table:taxonomy.release_axes`](table-taxonomy-release-axes.md)
- `term_revisions_pkey` · `CREATE UNIQUE INDEX term_revisions_pkey ON taxonomy.term_revisions USING btree (release_id, axis_id, term_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON taxonomy.term_revisions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of reads (inferred) · [`routine:api.vocabulary_terms(uuid,uuid,text,date,integer,integer)`](routine-api-vocabulary-terms-7f1d98451b.md), [`routine:catalogue.taxonomy(jsonb,uuid)`](routine-catalogue-taxonomy-e81e7a8d28.md)
- Target of references (catalogue) · [`constraint:taxonomy.assignments.assignments_release_id_axis_id_term_id_fkey`](table-taxonomy-assignments.md), [`constraint:taxonomy.broader_links.broader_links_release_id_axis_id_parent_id_fkey`](table-taxonomy-broader-links.md), [`constraint:taxonomy.broader_links.broader_links_release_id_axis_id_term_id_fkey`](table-taxonomy-broader-links.md), [`constraint:taxonomy.source_mappings.source_mappings_release_id_axis_id_term_id_fkey`](table-taxonomy-source-mappings.md)
- Target of writes (inferred) · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)
