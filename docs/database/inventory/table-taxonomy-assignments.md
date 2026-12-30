# taxonomy.assignments

[Home](../../README.md) · [Domain](../../domains/taxonomy.md) · [Contract](../../contracts/cards.md) · [Index](inventory-taxonomy.md)

One term from a precise vocabulary release applied to a service revision.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep adopted vocabulary versions and referenced assignments.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `release_id` | `uuid` | no |  | Immutable vocabulary edition. |
| `axis_id` | `uuid` | no |  | Exact classification dimension within a vocabulary. |
| `term_id` | `uuid` | no |  | Stable term identifier within an axis. |

## Keys and rules

- `assignments_pkey` · `PRIMARY KEY (revision_id, axis_id, term_id)`
- `assignments_release_id_axis_id_term_id_fkey` · `FOREIGN KEY (release_id, axis_id, term_id) REFERENCES taxonomy.term_revisions(release_id, axis_id, term_id)`
  - 0..many children to 1 parent · [`table:taxonomy.term_revisions`](table-taxonomy-term-revisions.md)
- `assignments_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES cards.service_revisions(revision_id)`
  - 0..many children to 1 parent · [`table:cards.service_revisions`](table-cards-service-revisions.md)
- `assignment_filter` · `CREATE INDEX assignment_filter ON taxonomy.assignments USING btree (release_id, axis_id, term_id, revision_id)`
- `assignments_pkey` · `CREATE UNIQUE INDEX assignments_pkey ON taxonomy.assignments USING btree (revision_id, axis_id, term_id)`

## Connections

- Target of reads (inferred) · [`routine:catalogue.assert_releasable(catalogue.releases,uuid)`](routine-catalogue-assert-releasable-52dbd4fb25.md), [`routine:catalogue.taxonomy(jsonb,uuid)`](routine-catalogue-taxonomy-e81e7a8d28.md)
- Target of writes (inferred) · [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md)
