# taxonomy.broader_links

[Home](../../README.md) · [Domain](../../domains/taxonomy.md) · [Contract](../../contracts/references.md) · [Index](inventory-taxonomy.md)

One directed edge to a broader term in the same edition. Cycles are rejected.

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
| `term_id` | `uuid` | no |  | Stable term identifier within an axis. |
| `parent_id` | `uuid` | no |  | Broader concept in the same edition and axis. |

## Keys and rules

- `broader_links_check` · `CHECK ((term_id <> parent_id))`
- `broader_links_pkey` · `PRIMARY KEY (release_id, axis_id, term_id, parent_id)`
- `broader_links_release_id_axis_id_parent_id_fkey` · `FOREIGN KEY (release_id, axis_id, parent_id) REFERENCES taxonomy.term_revisions(release_id, axis_id, term_id)`
  - 0..many children to 1 parent · [`table:taxonomy.term_revisions`](table-taxonomy-term-revisions.md)
- `broader_links_release_id_axis_id_term_id_fkey` · `FOREIGN KEY (release_id, axis_id, term_id) REFERENCES taxonomy.term_revisions(release_id, axis_id, term_id)`
  - 0..many children to 1 parent · [`table:taxonomy.term_revisions`](table-taxonomy-term-revisions.md)
- `broader_links_pkey` · `CREATE UNIQUE INDEX broader_links_pkey ON taxonomy.broader_links USING btree (release_id, axis_id, term_id, parent_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md), [`routine:api.vocabulary_terms(uuid,uuid,text,date,integer,integer)`](routine-api-vocabulary-terms-7f1d98451b.md)
- Write · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)

## Connections

- Target of reads (inferred) · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md), [`routine:api.vocabulary_terms(uuid,uuid,text,date,integer,integer)`](routine-api-vocabulary-terms-7f1d98451b.md)
- Target of writes (inferred) · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)
