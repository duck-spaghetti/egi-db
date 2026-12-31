# api.address_activate(uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Validate totals, compute metric positions and atomically switch the active build.

**routine** · installed, consumer migration planned · `005_references`

`(identifier uuid, expected_active uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Caller contract

Connect through `egi_reference_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

One `READ COMMITTED` transaction covers the build, street and civic batches and activation.

Check row counts and the prior active build. If the selection changed, refresh it before another attempt. Activating an incomplete build is forbidden.

### Example

```sql
SELECT * FROM api.address_activate(:build,:previous);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/05-references.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:geo.active_address_builds`](table-geo-active-address-builds.md), [`table:geo.address_builds`](table-geo-address-builds.md), [`table:geo.civic_numbers`](table-geo-civic-numbers.md), [`table:geo.streets`](table-geo-streets.md)
- Write · [`table:geo.active_address_builds`](table-geo-active-address-builds.md), [`table:geo.address_builds`](table-geo-address-builds.md), [`table:geo.civic_numbers`](table-geo-civic-numbers.md), [`table:geo.streets`](table-geo-streets.md)

## Connections

- Calls (inferred) · [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md), [`routine:geo.activate(uuid,uuid)`](routine-geo-activate-a0c1418ed6.md)
