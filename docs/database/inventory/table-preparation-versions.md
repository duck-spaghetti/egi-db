# preparation.versions

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

One frozen selection in the preparation history.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep frozen members and their evidence while referenced. Recovery creates new work.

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

## Connections

- Target of reads (inferred) · [`routine:preparation.check_pin(uuid,uuid)`](routine-preparation-check-pin-71dde4bebc.md)
- Target of references (catalogue) · [`constraint:catalogue.adoptions.adoptions_preparation_id_version_id_fkey`](table-catalogue-adoptions.md), [`constraint:preparation.members.members_preparation_id_version_id_fkey`](table-preparation-members.md), [`constraint:preparation.preparations.preparation_head`](table-preparation-preparations.md), [`constraint:preparation.versions.versions_preparation_id_prior_fkey`](table-preparation-versions.md)
- Target of writes (inferred) · [`routine:preparation."freeze"(uuid,uuid,text,uuid[])`](routine-preparation-freeze-5dc6572950.md)
