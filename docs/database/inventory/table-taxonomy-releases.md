# taxonomy.releases

[Home](../../README.md) · [Domain](../../domains/taxonomy.md) · [Contract](../../contracts/references.md) · [Index](inventory-taxonomy.md)

One sealed vocabulary release and its immutable producer inputs.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep adopted vocabulary versions and referenced assignments.

Review source mappings privately. Expose eligible labels through selected releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `release_id` | `uuid` | no | gen_random_uuid() | Immutable vocabulary edition. |
| `vocabulary_id` | `uuid` | no |  | Stable vocabulary identity across releases. |
| `version` | `text` | no |  | Producer edition label scoped to one vocabulary. |
| `parent` | `uuid` | yes |  | Optional exact parent release for a deliberate fork. |
| `name` | `text` | no |  | Display name preserved as entered. |
| `body` | `jsonb` | no |  | Complete producer bundle including original terms and mappings. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `releases_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `releases_name_check` · `CHECK (access.has_text(name))`
- `releases_parent_fkey` · `FOREIGN KEY (parent) REFERENCES taxonomy.releases(release_id)`
  - 0..many children to 0..1 parent · [`table:taxonomy.releases`](table-taxonomy-releases.md)
- `releases_pkey` · `PRIMARY KEY (release_id)`
- `releases_version_check` · `CHECK (access.has_text(version))`
- `releases_vocabulary_id_fkey` · `FOREIGN KEY (vocabulary_id) REFERENCES taxonomy.vocabularies(vocabulary_id)`
  - 0..many children to 1 parent · [`table:taxonomy.vocabularies`](table-taxonomy-vocabularies.md)
- `releases_vocabulary_id_version_key` · `UNIQUE (vocabulary_id, version)`
- `releases_pkey` · `CREATE UNIQUE INDEX releases_pkey ON taxonomy.releases USING btree (release_id)`
- `releases_vocabulary_id_version_key` · `CREATE UNIQUE INDEX releases_vocabulary_id_version_key ON taxonomy.releases USING btree (vocabulary_id, version)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON taxonomy.releases FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.vocabulary_axes(uuid)`](routine-api-vocabulary-axes-1b69039e0e.md), [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)
- Write · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)

## Connections

- Target of mentions (inferred) · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)
- Target of reads (inferred) · [`routine:api.vocabulary_axes(uuid)`](routine-api-vocabulary-axes-1b69039e0e.md), [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)
- Target of references (catalogue) · [`constraint:taxonomy.release_axes.release_axes_release_id_fkey`](table-taxonomy-release-axes.md), [`constraint:taxonomy.releases.releases_parent_fkey`](table-taxonomy-releases.md)
- Target of writes (inferred) · [`routine:api.vocabulary_release(text,text,jsonb,uuid)`](routine-api-vocabulary-release-e4ad27dada.md)
