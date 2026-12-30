# access.restore_gate

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Recovery interlock. Absence means a new installation. A closed gate denies normal callers.

**table** · internal · `002_access` → `004_sources`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Protect credentials and identities. Retain decision history separately from expired request state.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `singleton` | `boolean` | no | true | Single row for the restored database. |
| `nonce` | `uuid` | no |  | Independent lease on the latest secondary registry. |
| `backup_id` | `uuid` | no |  | Backup on which recovery is based. |
| `closed_at` | `timestamp with time zone` | no | clock_timestamp() | Time ordinary requests stopped. |
| `opened_at` | `timestamp with time zone` | yes |  | Successful recovery commit time, absent while access is closed. |
| `registry_digest` | `text` | yes |  | Verified secondary registry SHA-256, absent while closed. |

## Keys and rules

- `restore_gate_check` · `CHECK (((opened_at IS NULL) = (registry_digest IS NULL)))`
- `restore_gate_pkey` · `PRIMARY KEY (singleton)`
- `restore_gate_singleton_check` · `CHECK (singleton)`
- `restored_set` · `FOREIGN KEY (backup_id) REFERENCES sources.backup_sets(backup_id)`
  - 0..many children to 1 parent · [`table:sources.backup_sets`](table-sources-backup-sets.md)
- `restore_gate_pkey` · `CREATE UNIQUE INDEX restore_gate_pkey ON access.restore_gate USING btree (singleton)`

## Connections

- Target of reads (inferred) · [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:sources.policy_loss()`](routine-sources-policy-loss-807f430815.md), [`routine:sources.record_revocation()`](routine-sources-record-revocation-4e97501501.md)
- Target of writes (inferred) · [`routine:api.restore_close(uuid,uuid,text,timestamp with time zone)`](routine-api-restore-close-8436556ce6.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md)
