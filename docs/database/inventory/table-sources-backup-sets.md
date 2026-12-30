# sources.backup_sets

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

Protective fence before export and verified secondary receipt after completion.

**table** · internal · `004_sources`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Originals follow scoped retention and suppression rules. Backups and live uses fence deletion.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `backup_id` | `uuid` | no | gen_random_uuid() | Private backup snapshot identifier. |
| `created_by` | `uuid` | no |  | Creating actor. The first invitation is issued by the administrator before an actor exists. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `expires_at` | `timestamp with time zone` | no |  | Absolute expiry, exclusive. |
| `origin_xid` | `xid8` | no | pg_current_xact_id() | Full PostgreSQL transaction identifier of the creating operation. |
| `manifest` | `jsonb` | yes |  | Frozen membership of a backup. Null until the export transaction. |
| `secondary_receipt` | `text` | yes |  | Verified encrypted secondary copy reference. Null until complete. |
| `completed_at` | `timestamp with time zone` | yes |  | Time work finished. Absent while incomplete. |

## Keys and rules

- `backup_sets_check` · `CHECK ((expires_at > created_at))`
- `backup_sets_check1` · `CHECK (((completed_at IS NULL) = (secondary_receipt IS NULL)))`
- `backup_sets_check2` · `CHECK (((completed_at IS NULL) OR (manifest IS NOT NULL)))`
- `backup_sets_created_by_fkey` · `FOREIGN KEY (created_by) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `backup_sets_pkey` · `PRIMARY KEY (backup_id)`
- `backup_sets_secondary_receipt_check` · `CHECK (((secondary_receipt IS NULL) OR access.has_text(secondary_receipt)))`
- `backup_sets_pkey` · `CREATE UNIQUE INDEX backup_sets_pkey ON sources.backup_sets USING btree (backup_id)`

## Connections

- Target of mentions (inferred) · [`routine:api.backup_finish(uuid,jsonb,text)`](routine-api-backup-finish-3b59ad43c6.md), [`routine:api.backup_manifest(uuid)`](routine-api-backup-manifest-bc3e1d5d7d.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md)
- Target of reads (inferred) · [`routine:api.backup_finish(uuid,jsonb,text)`](routine-api-backup-finish-3b59ad43c6.md), [`routine:api.backup_manifest(uuid)`](routine-api-backup-manifest-bc3e1d5d7d.md), [`routine:api.operations_queue(integer,integer)`](routine-api-operations-queue-6e448111b1.md), [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:api.retention_plan()`](routine-api-retention-plan-23caf2afc4.md), [`routine:sources.policy_loss()`](routine-sources-policy-loss-807f430815.md), [`routine:sources.record_revocation()`](routine-sources-record-revocation-4e97501501.md)
- Target of references (catalogue) · [`constraint:access.restore_gate.restored_set`](table-access-restore-gate.md), [`constraint:sources.backup_contents.backup_contents_backup_id_fkey`](table-sources-backup-contents.md), [`constraint:sources.restore_attempts.restore_attempts_backup_id_fkey`](table-sources-restore-attempts.md)
- Target of writes (inferred) · [`routine:api.backup_begin(timestamp with time zone)`](routine-api-backup-begin-24cf6f3c0d.md), [`routine:api.backup_finish(uuid,jsonb,text)`](routine-api-backup-finish-3b59ad43c6.md), [`routine:api.backup_manifest(uuid)`](routine-api-backup-manifest-bc3e1d5d7d.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md)
