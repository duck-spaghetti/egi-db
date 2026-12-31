# catalogue.language_priorities

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

One language priority in a pinned configuration.

**table** · internal · `009_catalogue`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `configuration_id` | `uuid` | no |  | Catalogue configuration owning this language preference order. |
| `language` | `text` | no |  | Registered language code for the wording. |
| `priority` | `integer` | no |  | Position starting at one. Lower values take precedence. |

## Keys and rules

- `language_priorities_configuration_id_fkey` · `FOREIGN KEY (configuration_id) REFERENCES catalogue.configurations(configuration_id)`
  - 0..many children to 1 parent · [`table:catalogue.configurations`](table-catalogue-configurations.md)
- `language_priorities_configuration_id_priority_key` · `UNIQUE (configuration_id, priority)`
- `language_priorities_language_fkey` · `FOREIGN KEY (language) REFERENCES i18n.languages(code)`
  - 0..many children to 1 parent · [`table:i18n.languages`](table-i18n-languages.md)
- `language_priorities_pkey` · `PRIMARY KEY (configuration_id, language)`
- `language_priorities_priority_check` · `CHECK ((priority > 0))`
- `language_priorities_configuration_id_priority_key` · `CREATE UNIQUE INDEX language_priorities_configuration_id_priority_key ON catalogue.language_priorities USING btree (configuration_id, priority)`
- `language_priorities_pkey` · `CREATE UNIQUE INDEX language_priorities_pkey ON catalogue.language_priorities USING btree (configuration_id, language)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.catalogue_overview(uuid)`](routine-api-catalogue-overview-487dbca362.md)
- Write · [`routine:api.catalogue_settings(uuid,bigint,text[],jsonb,uuid[],text)`](routine-api-catalogue-settings-717dbf8f9b.md)

## Connections

- Target of reads (inferred) · [`routine:api.catalogue_overview(uuid)`](routine-api-catalogue-overview-487dbca362.md)
- Target of writes (inferred) · [`routine:api.catalogue_settings(uuid,bigint,text[],jsonb,uuid[],text)`](routine-api-catalogue-settings-717dbf8f9b.md)
