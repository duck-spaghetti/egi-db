# taxonomy.vocabularies

[Home](../../README.md) · [Domain](../../domains/taxonomy.md) · [Contract](../../contracts/references.md) · [Index](inventory-taxonomy.md)

Stable vocabulary independent of publication.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep adopted vocabulary versions and referenced assignments.

Review source mappings privately. Expose eligible labels through selected releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `vocabulary_id` | `uuid` | no | gen_random_uuid() | Stable vocabulary identity across releases. |
| `code` | `text` | no |  | Stable machine-readable code in this scope. |

## Keys and rules

- `vocabularies_code_check` · `CHECK (access.has_text(code))`
- `vocabularies_code_key` · `UNIQUE (code)`
- `vocabularies_pkey` · `PRIMARY KEY (vocabulary_id)`
- `vocabularies_code_key` · `CREATE UNIQUE INDEX vocabularies_code_key ON taxonomy.vocabularies USING btree (code)`
- `vocabularies_pkey` · `CREATE UNIQUE INDEX vocabularies_pkey ON taxonomy.vocabularies USING btree (vocabulary_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.vocabulary_axes(uuid)`](routine-api-vocabulary-axes-1b69039e0e.md), [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)
- Write · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)

## Connections

- Target of reads (inferred) · [`routine:api.vocabulary_axes(uuid)`](routine-api-vocabulary-axes-1b69039e0e.md), [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)
- Target of references (catalogue) · [`constraint:taxonomy.axes.axes_vocabulary_id_fkey`](table-taxonomy-axes.md), [`constraint:taxonomy.releases.releases_vocabulary_id_fkey`](table-taxonomy-releases.md)
- Target of writes (inferred) · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)
