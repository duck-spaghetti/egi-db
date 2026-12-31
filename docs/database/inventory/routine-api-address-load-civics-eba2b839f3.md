# api.address_load_civics(uuid,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Append civic records and original coordinates to a staging build.

**routine** · installed, consumer migration planned · `005_references`

`(identifier uuid, rows jsonb) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Caller contract

Connect through `egi_reference_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

One `READ COMMITTED` transaction covers the build, street and civic batches and activation.

Insert after streets. Repeated access IDs conflict. Restart the build after a failed batch.

### Example

```sql
SELECT * FROM api.address_load_civics(:build,'[{"access_id":"1","street_id":"1","civic":"2","longitude":12.5,"latitude":41.9,"method":"3"}]');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/catalogue-fixture.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:geo.address_builds`](table-geo-address-builds.md)
- Write · [`table:geo.civic_numbers`](table-geo-civic-numbers.md)

## Connections

- Calls (inferred) · [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md), [`routine:geo.load_accesses(uuid,jsonb)`](routine-geo-load-accesses-90484ea0a5.md)
