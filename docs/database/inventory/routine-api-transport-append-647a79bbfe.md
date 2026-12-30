# api.transport_append(uuid,text,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/transports.md) · [Index](inventory-api.md)

Append one of three typed JSON sections in chunks of at most 5,000 rows.

**routine** · installed, consumer migration planned · `003_transports`

`(p_load uuid, p_part text, p_rows jsonb) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_transport_loader EXECUTE

## Caller contract

Connect through `egi_transport_loader`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Keep begin, every append and finish in the same `READ COMMITTED` transaction. Leave both manifest files unchanged until a successful commit.

Send patterns first. Missing references or malformed rows raise 22023. Do not retransmit a chunk. Restart the edition if uncertain.

### Example

```sql
SELECT * FROM api.transport_append(:handle,'trips','[{"pattern":1,"trip_id":"01"}]');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/03-transports.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:transports.patterns`](table-transports-patterns.md), [`table:transports.versions`](table-transports-versions.md)
- Write · [`table:transports.departures`](table-transports-departures.md), [`table:transports.patterns`](table-transports-patterns.md), [`table:transports.trips`](table-transports-trips.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:transports.loading(uuid)`](routine-transports-loading-579e8f20bd.md)
- Reads (inferred) · [`table:transports.patterns`](table-transports-patterns.md)
- Writes (inferred) · [`table:transports.departures`](table-transports-departures.md), [`table:transports.patterns`](table-transports-patterns.md), [`table:transports.trips`](table-transports-trips.md)
