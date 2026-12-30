# catalogue.configurations

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Territory, language and vocabulary selection authored at one point in time.

**table** · internal · `009_catalogue`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `configuration_id` | `uuid` | no | gen_random_uuid() | Identifier of an immutable catalogue settings selection. |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `configurations_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `configurations_catalogue_id_configuration_id_key` · `UNIQUE (catalogue_id, configuration_id)`
- `configurations_catalogue_id_fkey` · `FOREIGN KEY (catalogue_id) REFERENCES catalogue.catalogues(catalogue_id)`
  - 0..many children to 1 parent · [`table:catalogue.catalogues`](table-catalogue-catalogues.md)
- `configurations_pkey` · `PRIMARY KEY (configuration_id)`
- `configurations_reason_check` · `CHECK (access.has_text(reason))`
- `configurations_catalogue_id_configuration_id_key` · `CREATE UNIQUE INDEX configurations_catalogue_id_configuration_id_key ON catalogue.configurations USING btree (catalogue_id, configuration_id)`
- `configurations_pkey` · `CREATE UNIQUE INDEX configurations_pkey ON catalogue.configurations USING btree (configuration_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Write · [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.catalogue_settings(uuid,bigint,text[],jsonb,uuid[],text)`](routine-api-catalogue-settings-717dbf8f9b.md)

## Connections

- Target of references (catalogue) · [`constraint:catalogue.catalogues.selected_configuration`](table-catalogue-catalogues.md), [`constraint:catalogue.language_priorities.language_priorities_configuration_id_fkey`](table-catalogue-language-priorities.md), [`constraint:catalogue.releases.releases_catalogue_id_configuration_id_fkey`](table-catalogue-releases.md), [`constraint:catalogue.taxonomy_adoptions.taxonomy_adoptions_configuration_id_fkey`](table-catalogue-taxonomy-adoptions.md), [`constraint:catalogue.territories.territories_configuration_id_fkey`](table-catalogue-territories.md)
- Target of writes (inferred) · [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.catalogue_settings(uuid,bigint,text[],jsonb,uuid[],text)`](routine-api-catalogue-settings-717dbf8f9b.md)
