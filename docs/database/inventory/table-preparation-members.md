# preparation.members

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

One item version per item included in a frozen preparation version.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep frozen members and their evidence while referenced. Recovery creates new work.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `version_id` | `uuid` | no |  | Exact frozen selection of item versions within a workspace. |
| `item_id` | `uuid` | no |  | Stable item within its preparation. May be absent for a whole-resource request. |
| `item_version` | `uuid` | no |  | Immutable exact version of a source item. |
| `ordinal` | `integer` | no |  | One-based position in the ordered collection. |

## Keys and rules

- `members_ordinal_check` · `CHECK ((ordinal > 0))`
- `members_pkey` · `PRIMARY KEY (version_id, item_id)`
- `members_preparation_id_item_id_item_version_fkey` · `FOREIGN KEY (preparation_id, item_id, item_version) REFERENCES preparation.item_versions(preparation_id, item_id, item_version)`
  - 0..many children to 1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `members_preparation_id_version_id_fkey` · `FOREIGN KEY (preparation_id, version_id) REFERENCES preparation.versions(preparation_id, version_id)`
  - 0..many children to 1 parent · [`table:preparation.versions`](table-preparation-versions.md)
- `members_preparation_id_version_id_item_id_item_version_key` · `UNIQUE (preparation_id, version_id, item_id, item_version)`
- `members_version_id_ordinal_key` · `UNIQUE (version_id, ordinal)`
- `member_history` · `CREATE INDEX member_history ON preparation.members USING btree (item_version)`
- `members_pkey` · `CREATE UNIQUE INDEX members_pkey ON preparation.members USING btree (version_id, item_id)`
- `members_preparation_id_version_id_item_id_item_version_key` · `CREATE UNIQUE INDEX members_preparation_id_version_id_item_id_item_version_key ON preparation.members USING btree (preparation_id, version_id, item_id, item_version)`
- `members_version_id_ordinal_key` · `CREATE UNIQUE INDEX members_version_id_ordinal_key ON preparation.members USING btree (version_id, ordinal)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON preparation.members FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of reads (inferred) · [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.preparation_compare(uuid,uuid,uuid)`](routine-api-preparation-compare-d065781271.md), [`routine:api.preparation_read(uuid,uuid,integer,integer)`](routine-api-preparation-read-a4d542bdbc.md), [`routine:catalogue."position"(jsonb,uuid,uuid,uuid,uuid,uuid)`](routine-catalogue-position-acc0ec283d.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md)
- Target of references (catalogue) · [`constraint:catalogue.adoption_members.adoption_members_preparation_id_version_id_item_id_item_ve_fkey`](table-catalogue-adoption-members.md)
- Target of writes (inferred) · [`routine:preparation."freeze"(uuid,uuid,text,uuid[])`](routine-preparation-freeze-5dc6572950.md)
