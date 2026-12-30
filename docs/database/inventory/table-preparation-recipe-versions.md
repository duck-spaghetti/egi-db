# preparation.recipe_versions

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Frozen parsing, normalization and mapping rules.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `recipe_version` | `uuid` | no | gen_random_uuid() | Exact recipe revision pinned by this run. |
| `recipe_id` | `uuid` | no |  | Reusable recipe in one preparation. |
| `version` | `text` | no |  | Caller-defined recipe revision label. |
| `rules` | `jsonb` | no |  | Immutable column mappings, transform rules and vocabulary pins. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `recipe_versions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `recipe_versions_pkey` · `PRIMARY KEY (recipe_version)`
- `recipe_versions_recipe_id_fkey` · `FOREIGN KEY (recipe_id) REFERENCES preparation.recipes(recipe_id)`
  - 0..many children to 1 parent · [`table:preparation.recipes`](table-preparation-recipes.md)
- `recipe_versions_recipe_id_version_key` · `UNIQUE (recipe_id, version)`
- `recipe_versions_rules_check` · `CHECK ((jsonb_typeof(rules) = 'object'::text))`
- `recipe_versions_version_check` · `CHECK (access.has_text(version))`
- `recipe_versions_pkey` · `CREATE UNIQUE INDEX recipe_versions_pkey ON preparation.recipe_versions USING btree (recipe_version)`
- `recipe_versions_recipe_id_version_key` · `CREATE UNIQUE INDEX recipe_versions_recipe_id_version_key ON preparation.recipe_versions USING btree (recipe_id, version)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON preparation.recipe_versions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.preparation_passage(uuid,uuid)`](routine-api-preparation-passage-001998925f.md), [`routine:api.preparation_run(uuid,uuid,text,text,jsonb,jsonb)`](routine-api-preparation-run-ed09e107d4.md)
- Write · [`routine:api.preparation_run(uuid,uuid,text,text,jsonb,jsonb)`](routine-api-preparation-run-ed09e107d4.md)

## Connections

- Target of reads (inferred) · [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.preparation_passage(uuid,uuid)`](routine-api-preparation-passage-001998925f.md), [`routine:api.preparation_run(uuid,uuid,text,text,jsonb,jsonb)`](routine-api-preparation-run-ed09e107d4.md)
- Target of references (catalogue) · [`constraint:preparation.processing_runs.processing_runs_recipe_version_fkey`](table-preparation-processing-runs.md)
- Target of writes (inferred) · [`routine:api.preparation_run(uuid,uuid,text,text,jsonb,jsonb)`](routine-api-preparation-run-ed09e107d4.md)
