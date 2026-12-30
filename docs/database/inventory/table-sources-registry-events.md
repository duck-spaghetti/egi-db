# sources.registry_events

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

Irreversible history of revoked grants, disabled principals and suppressions.

**table** · internal · `004_sources`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Originals follow scoped retention and suppression rules. Backups and live uses fence deletion.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `event_id` | `bigint` | no | identity always | Local sequence for ordering. Gaps are allowed. |
| `nonce` | `uuid` | no |  | Unique coordination key also recorded on the secondary. |
| `action` | `text` | no |  | Recorded operation on the subject. |
| `details` | `jsonb` | no |  | Additional event facts. Never store credentials. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `registry_events_nonce_fkey` · `FOREIGN KEY (nonce) REFERENCES sources.registry_fences(nonce)`
  - 0..many children to 1 parent · [`table:sources.registry_fences`](table-sources-registry-fences.md)
- `registry_events_pkey` · `PRIMARY KEY (event_id)`
- `registry_by_fence` · `CREATE INDEX registry_by_fence ON sources.registry_events USING btree (nonce)`
- `registry_events_pkey` · `CREATE UNIQUE INDEX registry_events_pkey ON sources.registry_events USING btree (event_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON sources.registry_events FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of owned by (catalogue) · [`sequence:sources.registry_events_event_id_seq`](sequence-sources-registry-events-event-id-seq.md)
- Target of reads (inferred) · [`routine:api.activity(timestamp with time zone,integer,integer)`](routine-api-activity-5662a8bfe1.md), [`routine:api.backup_manifest(uuid)`](routine-api-backup-manifest-bc3e1d5d7d.md), [`routine:api.operations_queue(integer,integer)`](routine-api-operations-queue-6e448111b1.md), [`routine:api.registry_begin(uuid)`](routine-api-registry-begin-37178c14b0.md), [`routine:api.registry_export()`](routine-api-registry-export-b79c4ec05d.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:sources.registry_snapshot()`](routine-sources-registry-snapshot-c66898badb.md)
- Target of writes (inferred) · [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:sources.policy_loss()`](routine-sources-policy-loss-807f430815.md), [`routine:sources.record_revocation()`](routine-sources-record-revocation-4e97501501.md)
