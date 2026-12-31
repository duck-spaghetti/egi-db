# api.transport_version(text,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/transports.md) · [Index](inventory-api.md)

Probe one completed version by exact pair. Empty means unavailable.

**routine** · installed, consumer migration planned · `003_transports`

`(p_feed text, p_version text) → TABLE(sha256 text, manifest_format text, patterns bigint, trips bigint, departure_rows bigint, minute_count bigint)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_transport_loader EXECUTE · egi_transport_reader EXECUTE

## Caller contract

Connect through `egi_transport_loader` or `egi_transport_reader`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.

Zero rows means absent or still staging. Probe the exact pair again after commit. An invalid feed raises 22023.

### Example

```sql
SELECT * FROM api.transport_version('roma_mobilita',concat(repeat('a',64),'-6'));
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/03-transports.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:transports.versions`](table-transports-versions.md)

## Connections

- Calls (inferred) · [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:transports.validate_identity(text,text)`](routine-transports-validate-identity-349cd6ef40.md)
- Reads (inferred) · [`table:transports.versions`](table-transports-versions.md)
