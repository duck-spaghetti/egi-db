# sources.resources

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

One monitored upstream document or stream belonging to a source.

**table** · internal · `004_sources`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Originals follow scoped retention and suppression rules. Backups and live uses fence deletion.

Treat receipts, paths, original bytes and independent registry data as private. Check the exact source grant.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `resource_id` | `uuid` | no | gen_random_uuid() | Stable monitored resource identity. |
| `source_id` | `uuid` | no |  | Registered origin of the material. |
| `resource_key` | `text` | no |  | Stable upstream identifier within this source. |

## Keys and rules

- `resources_pkey` · `PRIMARY KEY (resource_id)`
- `resources_resource_key_check` · `CHECK (access.has_text(resource_key))`
- `resources_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)`
  - 0..many children to 1 parent · [`table:sources.registry`](table-sources-registry.md)
- `resources_source_id_resource_id_key` · `UNIQUE (source_id, resource_id)`
- `resources_source_id_resource_key_key` · `UNIQUE (source_id, resource_key)`
- `resources_pkey` · `CREATE UNIQUE INDEX resources_pkey ON sources.resources USING btree (resource_id)`
- `resources_source_id_resource_id_key` · `CREATE UNIQUE INDEX resources_source_id_resource_id_key ON sources.resources USING btree (source_id, resource_id)`
- `resources_source_id_resource_key_key` · `CREATE UNIQUE INDEX resources_source_id_resource_key_key ON sources.resources USING btree (source_id, resource_key)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md)
- Write · [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md)

## Connections

- Target of reads (inferred) · [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md)
- Target of references (catalogue) · [`constraint:sources.acquisitions.acquisitions_source_id_resource_id_fkey`](table-sources-acquisitions.md)
- Target of writes (inferred) · [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md)
