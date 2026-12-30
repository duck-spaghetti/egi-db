# geo.active_address_builds

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Compare-and-swap pointer for the Rome reference dataset.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep referenced builds and past decisions. Re-evaluate positions after address changes.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `singleton` | `boolean` | no | true | One active pointer for the Rome dataset. |
| `snapshot_id` | `uuid` | no |  | Pinned ANNCSU build identity. |

## Keys and rules

- `active_address_builds_pkey` · `PRIMARY KEY (singleton)`
- `active_address_builds_singleton_check` · `CHECK (singleton)`
- `active_address_builds_snapshot_id_fkey` · `FOREIGN KEY (snapshot_id) REFERENCES geo.address_builds(snapshot_id)`
  - 0..many children to 1 parent · [`table:geo.address_builds`](table-geo-address-builds.md)
- `active_address_builds_pkey` · `CREATE UNIQUE INDEX active_address_builds_pkey ON geo.active_address_builds USING btree (singleton)`

## Connections

- Target of reads (inferred) · [`routine:geo.activate(uuid,uuid)`](routine-geo-activate-a0c1418ed6.md), [`routine:geo.pin(uuid)`](routine-geo-pin-90c6475ca2.md), [`routine:geo.status()`](routine-geo-status-5aa2238e32.md)
- Target of writes (inferred) · [`routine:geo.activate(uuid,uuid)`](routine-geo-activate-a0c1418ed6.md)
