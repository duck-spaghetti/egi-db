# sources.restore_attempts

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/operations.md) · [Index](inventory-sources.md)

One-use lease authorizing controlled recovery of a previously exported backup.

**table** · internal · `013_operations`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

A recovery lease lasts at most one hour. Completed recovery attempts retain their counts for review.

Treat receipts, paths, original bytes and independent registry data as private. Check the exact source grant.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `nonce` | `uuid` | no |  | Unique coordination key also recorded on the secondary. |
| `backup_id` | `uuid` | no |  | Private backup snapshot identifier. |
| `actor_id` | `uuid` | no |  | Registered operator who closed the restored database and owns this lease. |
| `origin_xid` | `xid8` | no | pg_current_xact_id() | Full PostgreSQL transaction identifier of the creating operation. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `expires_at` | `timestamp with time zone` | no |  | End of the independent recovery lease. Maximum duration is one hour. |
| `expected_digest` | `text` | no |  | Expected digest obtained from the independently leased secondary registry. |
| `completed_at` | `timestamp with time zone` | yes |  | Time work finished. Absent while incomplete. |
| `result` | `jsonb` | yes |  | Counts recorded on a successful recovery or null while closed. |

## Keys and rules

- `restore_attempts_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `restore_attempts_backup_id_fkey` · `FOREIGN KEY (backup_id) REFERENCES sources.backup_sets(backup_id)`
  - 0..many children to 1 parent · [`table:sources.backup_sets`](table-sources-backup-sets.md)
- `restore_attempts_check` · `CHECK (((expires_at > created_at) AND ((completed_at IS NULL) = (result IS NULL))))`
- `restore_attempts_expected_digest_check` · `CHECK ((expected_digest ~ '^[0-9a-f]{64}$'::text))`
- `restore_attempts_pkey` · `PRIMARY KEY (nonce)`
- `restore_attempts_pkey` · `CREATE UNIQUE INDEX restore_attempts_pkey ON sources.restore_attempts USING btree (nonce)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adapter_baseline()`](routine-api-adapter-baseline-ddfd4492ab.md), [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md)
- Write · [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md)

## Connections

- Target of mentions (inferred) · [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md)
- Target of reads (inferred) · [`routine:api.adapter_baseline()`](routine-api-adapter-baseline-ddfd4492ab.md), [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:catalogue.isolate_visitor_restore()`](routine-catalogue-isolate-visitor-restore-e6fe62bf0a.md)
- Target of writes (inferred) · [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md)
