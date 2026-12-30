# catalogue.taxonomy_adoptions

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Selected axis release during a half-open date interval for one configuration.

**table** · internal · `009_catalogue`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `configuration_id` | `uuid` | no |  | Exact immutable model and cost configuration. |
| `axis_id` | `uuid` | no |  | Exact classification dimension within a vocabulary. |
| `release_id` | `uuid` | no |  | Immutable vocabulary edition. |
| `valid_from` | `date` | no | '-infinity'::date | Inclusive first effective date. Null for an open start. |
| `valid_to` | `date` | no | 'infinity'::date | Exclusive upper date. Null for an open end. |

## Keys and rules

- `taxonomy_adoptions_check` · `CHECK ((valid_from < valid_to))`
- `taxonomy_adoptions_configuration_id_fkey` · `FOREIGN KEY (configuration_id) REFERENCES catalogue.configurations(configuration_id)`
  - 0..many children to 1 parent · [`table:catalogue.configurations`](table-catalogue-configurations.md)
- `taxonomy_adoptions_pkey` · `PRIMARY KEY (configuration_id, axis_id, valid_from)`
- `taxonomy_adoptions_release_id_axis_id_fkey` · `FOREIGN KEY (release_id, axis_id) REFERENCES taxonomy.release_axes(release_id, axis_id)`
  - 0..many children to 1 parent · [`table:taxonomy.release_axes`](table-taxonomy-release-axes.md)
- `taxonomy_adoptions_pkey` · `CREATE UNIQUE INDEX taxonomy_adoptions_pkey ON catalogue.taxonomy_adoptions USING btree (configuration_id, axis_id, valid_from)`

## Connections

- Target of reads (inferred) · [`routine:api.catalogue_overview(uuid)`](routine-api-catalogue-overview-487dbca362.md), [`routine:api.catalogue_settings(uuid,bigint,text[],jsonb,uuid[],text)`](routine-api-catalogue-settings-717dbf8f9b.md), [`routine:catalogue.assert_releasable(catalogue.releases,uuid)`](routine-catalogue-assert-releasable-52dbd4fb25.md), [`routine:catalogue.taxonomy(jsonb,uuid)`](routine-catalogue-taxonomy-e81e7a8d28.md)
- Target of writes (inferred) · [`routine:api.catalogue_settings(uuid,bigint,text[],jsonb,uuid[],text)`](routine-api-catalogue-settings-717dbf8f9b.md)
