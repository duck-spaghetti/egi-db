# api.transport_begin_load(text,text,text,text,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/transports.md) · [Index](inventory-api.md)

Reserve one exact edition for a single transaction using the capture manifest and normalized totals.

**routine** · installed, consumer migration planned · `003_transports`

`(p_feed text, p_version text, p_sha256 text, p_format text, p_expected jsonb) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_transport_loader EXECUTE

## Caller contract

Connect through `egi_transport_loader`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Keep begin, every append and finish in the same `READ COMMITTED` transaction. Leave both manifest files unchanged until a successful commit.

Use the capture hash and exact declared totals. Bad manifests raise 22023. Competing attempts on the pair wait for the first transaction.

### Example

```sql
SELECT * FROM api.transport_begin_load('roma_mobilita',concat(repeat('a',64),'-6'),repeat('a',64),'egi-transport/6','{"patterns":1,"trips":1,"departure_rows":1,"minute_count":2}');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/03-transports.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:transports.versions`](table-transports-versions.md)
- Write · [`table:transports.versions`](table-transports-versions.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:transports.validate_identity(text,text)`](routine-transports-validate-identity-349cd6ef40.md)
- Writes (inferred) · [`table:transports.versions`](table-transports-versions.md)
