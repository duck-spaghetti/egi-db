# preparation.versions

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

One frozen selection in the preparation history.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `version_id` | `uuid` | no | gen_random_uuid() | Exact frozen selection of item versions within a workspace. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `revision` | `bigint` | no |  | Monotone workspace revision guarding confirmation. |
| `prior` | `uuid` | yes |  | Preceding version, absent for a new identity. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `versions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `versions_pkey` · `PRIMARY KEY (version_id)`
- `versions_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES preparation.preparations(preparation_id)`
  - 0..many children to 1 parent · [`table:preparation.preparations`](table-preparation-preparations.md)
- `versions_preparation_id_prior_fkey` · `FOREIGN KEY (preparation_id, prior) REFERENCES preparation.versions(preparation_id, version_id)`
  - 0..many children to 0..1 parent · [`table:preparation.versions`](table-preparation-versions.md)
- `versions_preparation_id_revision_key` · `UNIQUE (preparation_id, revision)`
- `versions_preparation_id_version_id_key` · `UNIQUE (preparation_id, version_id)`
- `versions_reason_check` · `CHECK (access.has_text(reason))`
- `versions_pkey` · `CREATE UNIQUE INDEX versions_pkey ON preparation.versions USING btree (version_id)`
- `versions_preparation_id_revision_key` · `CREATE UNIQUE INDEX versions_preparation_id_revision_key ON preparation.versions USING btree (preparation_id, revision)`
- `versions_preparation_id_version_id_key` · `CREATE UNIQUE INDEX versions_preparation_id_version_id_key ON preparation.versions USING btree (preparation_id, version_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON preparation.versions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.catalogue_check(jsonb)`](routine-api-catalogue-check-5a86184c54.md), [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_snapshot(uuid,text,uuid,uuid,uuid,text,timestamp with time zone,uuid)`](routine-api-catalogue-snapshot-7483e7b875.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.preparation_compare(uuid,uuid,uuid)`](routine-api-preparation-compare-d065781271.md), [`routine:api.preparation_read(uuid,uuid,integer,integer)`](routine-api-preparation-read-a4d542bdbc.md)

## Connections

- Target of reads (inferred) · [`routine:preparation.check_pin(uuid,uuid)`](routine-preparation-check-pin-71dde4bebc.md)
- Target of references (catalogue) · [`constraint:catalogue.adoptions.adoptions_preparation_id_version_id_fkey`](table-catalogue-adoptions.md), [`constraint:preparation.members.members_preparation_id_version_id_fkey`](table-preparation-members.md), [`constraint:preparation.preparations.preparation_head`](table-preparation-preparations.md), [`constraint:preparation.versions.versions_preparation_id_prior_fkey`](table-preparation-versions.md)
- Target of writes (inferred) · [`routine:preparation."freeze"(uuid,uuid,text,uuid[])`](routine-preparation-freeze-5dc6572950.md)
