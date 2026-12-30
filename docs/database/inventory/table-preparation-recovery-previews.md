# preparation.recovery_previews

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Bounded field-level recovery comparison for one unchanged item head.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `preview_id` | `uuid` | no | gen_random_uuid() | Time-limited same-item recovery handle for its creator. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `item_id` | `uuid` | no |  | Stable item within its preparation. May be absent for a whole-resource request. |
| `item_version` | `uuid` | no |  | Immutable exact version of a source item. |
| `origin` | `uuid` | no |  | Exact older version of the same item supplying the fields. |
| `fields` | `text[]` | no |  | Top-level field names to restore, preserving absence and explicit clears. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `expires_at` | `timestamp with time zone` | no | (clock_timestamp() + '00:15:00'::interval) | Absolute expiry, exclusive. |
| `result` | `uuid` | yes |  | New item version after successful recovery. Null until applied. |

## Keys and rules

- `recovery_previews_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `recovery_previews_fields_check` · `CHECK ((cardinality(fields) > 0))`
- `recovery_previews_pkey` · `PRIMARY KEY (preview_id)`
- `recovery_previews_preparation_id_item_id_item_version_fkey` · `FOREIGN KEY (preparation_id, item_id, item_version) REFERENCES preparation.item_versions(preparation_id, item_id, item_version)`
  - 0..many children to 1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `recovery_previews_preparation_id_item_id_origin_fkey` · `FOREIGN KEY (preparation_id, item_id, origin) REFERENCES preparation.item_versions(preparation_id, item_id, item_version)`
  - 0..many children to 1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `recovery_previews_result_fkey` · `FOREIGN KEY (result) REFERENCES preparation.item_versions(item_version)`
  - 0..many children to 0..1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `recovery_previews_pkey` · `CREATE UNIQUE INDEX recovery_previews_pkey ON preparation.recovery_previews USING btree (preview_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md)
- Write · [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_recovery_preview(uuid,uuid,uuid,text[])`](routine-api-preparation-recovery-preview-d8ad69ca05.md)

## Connections

- Target of mentions (inferred) · [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md)
- Target of reads (inferred) · [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md)
- Target of writes (inferred) · [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_recovery_preview(uuid,uuid,uuid,text[])`](routine-api-preparation-recovery-preview-d8ad69ca05.md)
