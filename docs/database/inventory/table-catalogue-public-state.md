# catalogue.public_state

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Global cache generation. The empty installation has an implicit generation of zero.

**table** · internal · `010_moderation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `singleton` | `boolean` | no | true | At most one global public sequence row. |
| `generation` | `bigint` | no | 0 | Counter incremented atomically with each externally visible change. |

## Keys and rules

- `public_state_pkey` · `PRIMARY KEY (singleton)`
- `public_state_singleton_check` · `CHECK (singleton)`
- `public_state_pkey` · `CREATE UNIQUE INDEX public_state_pkey ON catalogue.public_state USING btree (singleton)`

## Connections

- Target of mentions (inferred) · [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:catalogue.invalidate(uuid,boolean)`](routine-catalogue-invalidate-e61877c9b3.md)
- Target of reads (inferred) · [`routine:api.public_sequence(uuid)`](routine-api-public-sequence-4cb6fbbaf2.md)
- Target of writes (inferred) · [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:catalogue.invalidate(uuid,boolean)`](routine-catalogue-invalidate-e61877c9b3.md)
