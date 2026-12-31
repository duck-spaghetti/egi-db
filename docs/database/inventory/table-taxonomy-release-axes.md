# taxonomy.release_axes

[Home](../../README.md) · [Domain](../../domains/taxonomy.md) · [Contract](../../contracts/references.md) · [Index](inventory-taxonomy.md)

Exact membership and label of an axis in a release.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep adopted vocabulary versions and referenced assignments.

Review source mappings privately. Expose eligible labels through selected releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `release_id` | `uuid` | no |  | Immutable vocabulary edition. |
| `axis_id` | `uuid` | no |  | Exact classification dimension within a vocabulary. |
| `label` | `text` | no |  | Human-readable label as supplied. |

## Keys and rules

- `release_axes_axis_id_fkey` · `FOREIGN KEY (axis_id) REFERENCES taxonomy.axes(axis_id)`
  - 0..many children to 1 parent · [`table:taxonomy.axes`](table-taxonomy-axes.md)
- `release_axes_label_check` · `CHECK (access.has_text(label))`
- `release_axes_pkey` · `PRIMARY KEY (release_id, axis_id)`
- `release_axes_release_id_fkey` · `FOREIGN KEY (release_id) REFERENCES taxonomy.releases(release_id)`
  - 0..many children to 1 parent · [`table:taxonomy.releases`](table-taxonomy-releases.md)
- `release_axes_pkey` · `CREATE UNIQUE INDEX release_axes_pkey ON taxonomy.release_axes USING btree (release_id, axis_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.vocabulary_axes(uuid)`](routine-api-vocabulary-axes-1b69039e0e.md)
- Write · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)

## Connections

- Target of reads (inferred) · [`routine:api.vocabulary_axes(uuid)`](routine-api-vocabulary-axes-1b69039e0e.md)
- Target of references (catalogue) · [`constraint:catalogue.taxonomy_adoptions.taxonomy_adoptions_release_id_axis_id_fkey`](table-catalogue-taxonomy-adoptions.md), [`constraint:taxonomy.term_revisions.term_revisions_release_id_axis_id_fkey`](table-taxonomy-term-revisions.md)
- Target of writes (inferred) · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)
