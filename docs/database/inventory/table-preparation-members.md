# preparation.members

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

One item version per item included in a frozen preparation version.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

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

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.preparation_compare(uuid,uuid,uuid)`](routine-api-preparation-compare-d065781271.md), [`routine:api.preparation_read(uuid,uuid,integer,integer)`](routine-api-preparation-read-a4d542bdbc.md)

## Connections

- Target of reads (inferred) · [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.preparation_compare(uuid,uuid,uuid)`](routine-api-preparation-compare-d065781271.md), [`routine:api.preparation_read(uuid,uuid,integer,integer)`](routine-api-preparation-read-a4d542bdbc.md), [`routine:catalogue."position"(jsonb,uuid,uuid,uuid,uuid,uuid)`](routine-catalogue-position-acc0ec283d.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md)
- Target of references (catalogue) · [`constraint:catalogue.adoption_members.adoption_members_preparation_id_version_id_item_id_item_ve_fkey`](table-catalogue-adoption-members.md)
- Target of writes (inferred) · [`routine:preparation."freeze"(uuid,uuid,text,uuid[])`](routine-preparation-freeze-5dc6572950.md)
