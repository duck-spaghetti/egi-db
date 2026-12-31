# preparation.recipes

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Stable code for a reusable processing recipe.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `recipe_id` | `uuid` | no | gen_random_uuid() | Reusable recipe in one preparation. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `code` | `text` | no |  | Stable machine-readable code in this scope. |

## Keys and rules

- `recipes_code_check` · `CHECK (access.has_text(code))`
- `recipes_pkey` · `PRIMARY KEY (recipe_id)`
- `recipes_preparation_id_code_key` · `UNIQUE (preparation_id, code)`
- `recipes_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES preparation.preparations(preparation_id)`
  - 0..many children to 1 parent · [`table:preparation.preparations`](table-preparation-preparations.md)
- `recipes_pkey` · `CREATE UNIQUE INDEX recipes_pkey ON preparation.recipes USING btree (recipe_id)`
- `recipes_preparation_id_code_key` · `CREATE UNIQUE INDEX recipes_preparation_id_code_key ON preparation.recipes USING btree (preparation_id, code)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.preparation_run(uuid,uuid,text,text,jsonb,jsonb)`](routine-api-preparation-run-ed09e107d4.md)
- Write · [`routine:api.preparation_run(uuid,uuid,text,text,jsonb,jsonb)`](routine-api-preparation-run-ed09e107d4.md)

## Connections

- Target of reads (inferred) · [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.preparation_run(uuid,uuid,text,text,jsonb,jsonb)`](routine-api-preparation-run-ed09e107d4.md)
- Target of references (catalogue) · [`constraint:preparation.recipe_versions.recipe_versions_recipe_id_fkey`](table-preparation-recipe-versions.md)
- Target of writes (inferred) · [`routine:api.preparation_run(uuid,uuid,text,text,jsonb,jsonb)`](routine-api-preparation-run-ed09e107d4.md)
