# preparation.recovery_origins

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Historical item version supplying a selectively restored field.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `item_version` | `uuid` | no |  | Immutable exact version of a source item. |
| `field` | `text` | no |  | Field path within the described entity. |
| `origin` | `uuid` | no |  | Item version that supplied this recovered field. |

## Keys and rules

- `recovery_origins_item_version_fkey` · `FOREIGN KEY (item_version) REFERENCES preparation.item_versions(item_version)`
  - 0..many children to 1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `recovery_origins_origin_fkey` · `FOREIGN KEY (origin) REFERENCES preparation.item_versions(item_version)`
  - 0..many children to 1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `recovery_origins_pkey` · `PRIMARY KEY (item_version, field)`
- `recovery_origins_pkey` · `CREATE UNIQUE INDEX recovery_origins_pkey ON preparation.recovery_origins USING btree (item_version, field)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md)
- Write · [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md)

## Connections

- Target of reads (inferred) · [`routine:catalogue.input_history(uuid[])`](routine-catalogue-input-history-d6fcc7c8e2.md)
- Target of writes (inferred) · [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md)
