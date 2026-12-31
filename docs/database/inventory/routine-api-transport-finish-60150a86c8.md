# api.transport_finish(uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/transports.md) · [Index](inventory-api.md)

Check totals and complete trip coverage, then seal a new edition or verify exact semantic replay.

**routine** · installed, consumer migration planned · `003_transports`

`(p_load uuid) → text`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_transport_loader EXECUTE

## Caller contract

Connect through `egi_transport_loader`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Keep begin, every append and finish in the same `READ COMMITTED` transaction. Leave both manifest files unchanged until a successful commit.

Commit after created or replayed. A changed replay raises 23505. Mismatched totals raise 22023. An unfinished handle prevents commit.

### Example

```sql
SELECT * FROM api.transport_finish(:handle);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/03-transports.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:transports.departures`](table-transports-departures.md), [`table:transports.patterns`](table-transports-patterns.md), [`table:transports.trips`](table-transports-trips.md), [`table:transports.versions`](table-transports-versions.md)
- Write · [`table:transports.departures`](table-transports-departures.md), [`table:transports.patterns`](table-transports-patterns.md), [`table:transports.trips`](table-transports-trips.md), [`table:transports.versions`](table-transports-versions.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:transports.loading(uuid)`](routine-transports-loading-579e8f20bd.md), [`routine:transports.same_export(uuid,uuid)`](routine-transports-same-export-f9901c6c53.md)
- Mentions (inferred) · [`table:transports.versions`](table-transports-versions.md)
- Reads (inferred) · [`table:transports.departures`](table-transports-departures.md), [`table:transports.patterns`](table-transports-patterns.md), [`table:transports.trips`](table-transports-trips.md), [`table:transports.versions`](table-transports-versions.md)
- Writes (inferred) · [`table:transports.departures`](table-transports-departures.md), [`table:transports.patterns`](table-transports-patterns.md), [`table:transports.trips`](table-transports-trips.md), [`table:transports.versions`](table-transports-versions.md)
