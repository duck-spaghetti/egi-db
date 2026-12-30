# preparation.processing_runs

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Attributed execution of a pinned recipe with its exact parameters.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep frozen members and their evidence while referenced. Recovery creates new work.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `run_id` | `uuid` | no | gen_random_uuid() | Attributed processing run. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `recipe_version` | `uuid` | no |  | Exact recipe revision pinned by this run. |
| `parameters` | `jsonb` | no |  | Execution settings including the parser delimiter when used. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `processing_runs_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `processing_runs_parameters_check` · `CHECK ((jsonb_typeof(parameters) = 'object'::text))`
- `processing_runs_pkey` · `PRIMARY KEY (run_id)`
- `processing_runs_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES preparation.preparations(preparation_id)`
  - 0..many children to 1 parent · [`table:preparation.preparations`](table-preparation-preparations.md)
- `processing_runs_preparation_id_run_id_key` · `UNIQUE (preparation_id, run_id)`
- `processing_runs_recipe_version_fkey` · `FOREIGN KEY (recipe_version) REFERENCES preparation.recipe_versions(recipe_version)`
  - 0..many children to 1 parent · [`table:preparation.recipe_versions`](table-preparation-recipe-versions.md)
- `processing_runs_pkey` · `CREATE UNIQUE INDEX processing_runs_pkey ON preparation.processing_runs USING btree (run_id)`
- `processing_runs_preparation_id_run_id_key` · `CREATE UNIQUE INDEX processing_runs_preparation_id_run_id_key ON preparation.processing_runs USING btree (preparation_id, run_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON preparation.processing_runs FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of reads (inferred) · [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md), [`routine:api.preparation_ingest(uuid,uuid,uuid,uuid,uuid,bytea,jsonb)`](routine-api-preparation-ingest-857755a211.md), [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.preparation_passage(uuid,uuid)`](routine-api-preparation-passage-001998925f.md), [`routine:api.sync_stage(uuid,uuid,jsonb)`](routine-api-sync-stage-9beab0fda4.md)
- Target of references (catalogue) · [`constraint:preparation.edition_members.edition_members_preparation_id_run_id_fkey`](table-preparation-edition-members.md), [`constraint:preparation.interpretations.interpretations_run_id_fkey`](table-preparation-interpretations.md), [`constraint:preparation.record_versions.record_versions_preparation_id_run_id_fkey`](table-preparation-record-versions.md)
- Target of writes (inferred) · [`routine:api.preparation_run(uuid,uuid,text,text,jsonb,jsonb)`](routine-api-preparation-run-ed09e107d4.md)
