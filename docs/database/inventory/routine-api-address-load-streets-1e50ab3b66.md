# api.address_load_streets(uuid,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Append up to ten thousand streets to a staging build.

**routine** · installed, consumer migration planned · `005_references`

`(identifier uuid, rows jsonb) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Caller contract

Connect through `egi_reference_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

One `READ COMMITTED` transaction covers the build, street and civic batches and activation.

Each street belongs to this build. A duplicate street or inconsistent total prevents activation. Retry the entire build.

### Example

```sql
SELECT * FROM api.address_load_streets(:build,'[{"street_id":"1","municipality_code":"058091","name":"VIA OSTIENSE","declared_accesses":7}]');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/catalogue-fixture.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:geo.address_builds`](table-geo-address-builds.md)
- Write · [`table:geo.streets`](table-geo-streets.md)

## Connections

- Calls (inferred) · [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md), [`routine:geo.load_streets(uuid,jsonb)`](routine-geo-load-streets-fd1d5a8dd4.md)
