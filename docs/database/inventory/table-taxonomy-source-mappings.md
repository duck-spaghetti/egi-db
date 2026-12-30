# taxonomy.source_mappings

[Home](../../README.md) · [Domain](../../domains/taxonomy.md) · [Contract](../../contracts/references.md) · [Index](inventory-taxonomy.md)

Original producer label mapped to an exact released term.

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
| `source_id` | `uuid` | no |  | Registered origin of the material. |
| `mapping_version` | `text` | no |  | Version of the mapping applied to the source records. |
| `source_label` | `text` | no |  | Original upstream label, without editorial normalization. |
| `term_id` | `uuid` | no |  | Stable term identifier within an axis. |

## Keys and rules

- `source_mappings_mapping_version_check` · `CHECK (access.has_text(mapping_version))`
- `source_mappings_pkey` · `PRIMARY KEY (release_id, axis_id, source_id, source_label)`
- `source_mappings_release_id_axis_id_term_id_fkey` · `FOREIGN KEY (release_id, axis_id, term_id) REFERENCES taxonomy.term_revisions(release_id, axis_id, term_id)`
  - 0..many children to 1 parent · [`table:taxonomy.term_revisions`](table-taxonomy-term-revisions.md)
- `source_mappings_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)`
  - 0..many children to 1 parent · [`table:sources.registry`](table-sources-registry.md)
- `source_mappings_source_label_check` · `CHECK (access.has_text(source_label))`
- `source_mappings_pkey` · `CREATE UNIQUE INDEX source_mappings_pkey ON taxonomy.source_mappings USING btree (release_id, axis_id, source_id, source_label)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.vocabulary_mapping(uuid,uuid,uuid)`](routine-api-vocabulary-mapping-53d05abd68.md)
- Write · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)

## Connections

- Target of reads (inferred) · [`routine:api.vocabulary_mapping(uuid,uuid,uuid)`](routine-api-vocabulary-mapping-53d05abd68.md)
- Target of writes (inferred) · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)
