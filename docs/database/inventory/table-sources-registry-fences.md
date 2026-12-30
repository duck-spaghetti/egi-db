# sources.registry_fences

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

One secondary-first permission transaction and acknowledgement.

**table** · internal · `004_sources`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Originals follow scoped retention and suppression rules. Backups and live uses fence deletion.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `nonce` | `uuid` | no |  | Unique coordination key also recorded on the secondary. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `origin_xid` | `xid8` | no | pg_current_xact_id() | Full PostgreSQL transaction identifier of the creating operation. |
| `requested_at` | `timestamp with time zone` | no | clock_timestamp() | Time the coordinator registered the pending secondary change. |
| `acknowledged_at` | `timestamp with time zone` | yes |  | Time the coordinator verified secondary publication. Null while unconfirmed. |
| `digest` | `text` | yes |  | Confirmed secondary registry digest. Null until acknowledged. |

## Keys and rules

- `registry_fences_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `registry_fences_check` · `CHECK (((acknowledged_at IS NULL) = (digest IS NULL)))`
- `registry_fences_origin_xid_key` · `UNIQUE (origin_xid)`
- `registry_fences_pkey` · `PRIMARY KEY (nonce)`
- `registry_fences_origin_xid_key` · `CREATE UNIQUE INDEX registry_fences_origin_xid_key ON sources.registry_fences USING btree (origin_xid)`
- `registry_fences_pkey` · `CREATE UNIQUE INDEX registry_fences_pkey ON sources.registry_fences USING btree (nonce)`

## Connections

- Target of reads (inferred) · [`routine:api.operations_queue(integer,integer)`](routine-api-operations-queue-6e448111b1.md), [`routine:api.registry_ack(uuid,text)`](routine-api-registry-ack-103b5dc71f.md), [`routine:api.registry_begin(uuid)`](routine-api-registry-begin-37178c14b0.md), [`routine:api.registry_export()`](routine-api-registry-export-b79c4ec05d.md), [`routine:sources.policy_loss()`](routine-sources-policy-loss-807f430815.md), [`routine:sources.record_revocation()`](routine-sources-record-revocation-4e97501501.md)
- Target of references (catalogue) · [`constraint:sources.registry_events.registry_events_nonce_fkey`](table-sources-registry-events.md)
- Target of writes (inferred) · [`routine:api.registry_ack(uuid,text)`](routine-api-registry-ack-103b5dc71f.md), [`routine:api.registry_begin(uuid)`](routine-api-registry-begin-37178c14b0.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md)
