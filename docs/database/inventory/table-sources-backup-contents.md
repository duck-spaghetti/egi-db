# sources.backup_contents

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

Content membership frozen with the dump snapshot.

**table** · internal · `004_sources`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Originals follow scoped retention and suppression rules. Backups and live uses fence deletion.

Treat receipts, paths, original bytes and independent registry data as private. Check the exact source grant.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `backup_id` | `uuid` | no |  | Private backup snapshot identifier. |
| `content_id` | `uuid` | no |  | Identity of verified bytes inside a sharing domain. |

## Keys and rules

- `backup_contents_backup_id_fkey` · `FOREIGN KEY (backup_id) REFERENCES sources.backup_sets(backup_id)`
  - 0..many children to 1 parent · [`table:sources.backup_sets`](table-sources-backup-sets.md)
- `backup_contents_content_id_fkey` · `FOREIGN KEY (content_id) REFERENCES sources.contents(content_id)`
  - 0..many children to 1 parent · [`table:sources.contents`](table-sources-contents.md)
- `backup_contents_pkey` · `PRIMARY KEY (backup_id, content_id)`
- `backup_contents_pkey` · `CREATE UNIQUE INDEX backup_contents_pkey ON sources.backup_contents USING btree (backup_id, content_id)`
- `backup_dependencies` · `CREATE INDEX backup_dependencies ON sources.backup_contents USING btree (content_id, backup_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.retention_plan()`](routine-api-retention-plan-23caf2afc4.md)
- Write · [`routine:api.backup_manifest(uuid)`](routine-api-backup-manifest-bc3e1d5d7d.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md)

## Connections

- Target of reads (inferred) · [`routine:api.retention_plan()`](routine-api-retention-plan-23caf2afc4.md)
- Target of writes (inferred) · [`routine:api.backup_manifest(uuid)`](routine-api-backup-manifest-bc3e1d5d7d.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md)
