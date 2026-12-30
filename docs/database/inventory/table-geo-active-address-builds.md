# geo.active_address_builds

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Compare-and-swap pointer for the Rome reference dataset.

**table** · internal · `005_references`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep referenced builds and past decisions. Re-evaluate positions after address changes.

Keep requests, raw observations and attribution private. Project only authorized reference data or eligible positions.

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

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.address_activate(uuid,uuid)`](routine-api-address-activate-2b8d67cadc.md), [`routine:api.address_lookup(text,text,uuid,boolean)`](routine-api-address-lookup-c45ea1bb1c.md), [`routine:api.address_status()`](routine-api-address-status-e224ac887a.md), [`routine:api.address_suggest(text,text,uuid,boolean,text)`](routine-api-address-suggest-5f46ee2f23.md), [`routine:api.position_observe(uuid,uuid,uuid,double precision,double precision,text,text,numeric)`](routine-api-position-observe-8bedb523e8.md), [`routine:api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)`](routine-api-position-request-5705967ce8.md), [`routine:api.position_review(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-position-review-d346eb7c72.md)
- Write · [`routine:api.address_activate(uuid,uuid)`](routine-api-address-activate-2b8d67cadc.md)

## Connections

- Target of reads (inferred) · [`routine:geo.activate(uuid,uuid)`](routine-geo-activate-a0c1418ed6.md), [`routine:geo.pin(uuid)`](routine-geo-pin-90c6475ca2.md), [`routine:geo.status()`](routine-geo-status-5aa2238e32.md)
- Target of writes (inferred) · [`routine:geo.activate(uuid,uuid)`](routine-geo-activate-a0c1418ed6.md)
