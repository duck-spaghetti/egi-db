# preparation.requests

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Immutable request digests and receipts scoped to workspace and actor.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `actor_id` | `uuid` | no |  | Principal whose request key determines the replay scope. |
| `request_key` | `uuid` | no |  | Caller-assigned retry identifier within the actor and target. |
| `operation` | `text` | no |  | Receipt type bound to the exact request digest. |
| `digest` | `text` | no |  | SHA-256 of canonical JSONB text in UTF-8. |
| `receipt` | `jsonb` | no |  | Immutable result for an accepted request. Absent before completion. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `requests_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `requests_pkey` · `PRIMARY KEY (preparation_id, actor_id, request_key)`
- `requests_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES preparation.preparations(preparation_id)`
  - 0..many children to 1 parent · [`table:preparation.preparations`](table-preparation-preparations.md)
- `requests_pkey` · `CREATE UNIQUE INDEX requests_pkey ON preparation.requests USING btree (preparation_id, actor_id, request_key)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON preparation.requests FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_freeze(uuid,uuid,bigint,text,uuid[])`](routine-api-preparation-freeze-2d8b23bf2d.md), [`routine:api.preparation_ingest(uuid,uuid,uuid,uuid,uuid,bytea,jsonb)`](routine-api-preparation-ingest-857755a211.md), [`routine:api.preparation_link(uuid,uuid,bigint,uuid)`](routine-api-preparation-link-af6eb61a1a.md), [`routine:api.preparation_rename(uuid,uuid,bigint,text,text)`](routine-api-preparation-rename-0822e78e83.md), [`routine:api.preparation_run(uuid,uuid,text,text,jsonb,jsonb)`](routine-api-preparation-run-ed09e107d4.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md)
- Write · [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_freeze(uuid,uuid,bigint,text,uuid[])`](routine-api-preparation-freeze-2d8b23bf2d.md), [`routine:api.preparation_ingest(uuid,uuid,uuid,uuid,uuid,bytea,jsonb)`](routine-api-preparation-ingest-857755a211.md), [`routine:api.preparation_link(uuid,uuid,bigint,uuid)`](routine-api-preparation-link-af6eb61a1a.md), [`routine:api.preparation_rename(uuid,uuid,bigint,text,text)`](routine-api-preparation-rename-0822e78e83.md), [`routine:api.preparation_run(uuid,uuid,text,text,jsonb,jsonb)`](routine-api-preparation-run-ed09e107d4.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md)

## Connections

- Target of mentions (inferred) · [`routine:preparation.replayed(uuid,uuid,uuid,text,jsonb)`](routine-preparation-replayed-bbf173ab35.md)
- Target of reads (inferred) · [`routine:preparation.replayed(uuid,uuid,uuid,text,jsonb)`](routine-preparation-replayed-bbf173ab35.md)
- Target of writes (inferred) · [`routine:preparation.remember(uuid,uuid,uuid,text,jsonb,jsonb)`](routine-preparation-remember-174abfce36.md)
