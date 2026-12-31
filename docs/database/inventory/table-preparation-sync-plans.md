# preparation.sync_plans

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Time-limited importer comparison bound to the current workspace revision.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `token` | `uuid` | no | gen_random_uuid() | Random single-plan identifier bound to the authenticated actor and observed workspace revision. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `source_id` | `uuid` | no |  | Registered origin of the material. |
| `actor_id` | `uuid` | no |  | Human or registered service actor responsible for this action. |
| `request_key` | `uuid` | no |  | Caller-assigned retry identifier within the actor and target. |
| `revision` | `bigint` | no |  | Monotone workspace revision guarding confirmation. |
| `body` | `jsonb` | no |  | Original validated request for exact replay comparison. |
| `preview` | `jsonb` | no |  | Exact predicted actions by producer key. |
| `expires_at` | `timestamp with time zone` | no | (clock_timestamp() + '00:30:00'::interval) | Exclusive deadline for first confirmation, 30 minutes from staging. |

## Keys and rules

- `sync_plans_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `sync_plans_pkey` · `PRIMARY KEY (token)`
- `sync_plans_preparation_id_actor_id_request_key_key` · `UNIQUE (preparation_id, actor_id, request_key)`
- `sync_plans_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES preparation.preparations(preparation_id)`
  - 0..many children to 1 parent · [`table:preparation.preparations`](table-preparation-preparations.md)
- `sync_plans_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)`
  - 0..many children to 1 parent · [`table:sources.registry`](table-sources-registry.md)
- `sync_plans_pkey` · `CREATE UNIQUE INDEX sync_plans_pkey ON preparation.sync_plans USING btree (token)`
- `sync_plans_preparation_id_actor_id_request_key_key` · `CREATE UNIQUE INDEX sync_plans_preparation_id_actor_id_request_key_key ON preparation.sync_plans USING btree (preparation_id, actor_id, request_key)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.sync_stage(uuid,uuid,jsonb)`](routine-api-sync-stage-9beab0fda4.md)
- Write · [`routine:api.sync_stage(uuid,uuid,jsonb)`](routine-api-sync-stage-9beab0fda4.md)

## Connections

- Target of mentions (inferred) · [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.sync_stage(uuid,uuid,jsonb)`](routine-api-sync-stage-9beab0fda4.md)
- Target of reads (inferred) · [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.sync_stage(uuid,uuid,jsonb)`](routine-api-sync-stage-9beab0fda4.md), [`routine:catalogue.check_machine(catalogue.adoptions,uuid,text)`](routine-catalogue-check-machine-cee818641b.md), [`routine:catalogue.trace_release(uuid,boolean)`](routine-catalogue-trace-release-e34d6ca1b3.md)
- Target of references (catalogue) · [`constraint:preparation.sync_versions.sync_versions_token_fkey`](table-preparation-sync-versions.md)
- Target of writes (inferred) · [`routine:api.sync_stage(uuid,uuid,jsonb)`](routine-api-sync-stage-9beab0fda4.md)
