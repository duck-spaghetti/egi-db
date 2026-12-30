# api.transport_trip_patterns(text,text,text[])

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/transports.md) · [Index](inventory-api.md)

Resolve exported trips to route, direction and headsign, including trips with no boardings.

**routine** · installed, consumer migration planned · `003_transports`

`(p_feed text, p_version text, p_trip_ids text[]) → TABLE(trip_id text, route_id text, direction_id text, headsign text)`

plpgsql · definer · `plan_cache_mode=force_generic_plan, search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_transport_reader EXECUTE

## Caller contract

Connect through `egi_transport_reader`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.

An unknown trip returns no row. A missing edition raises P0002. Trips without boardings remain resolvable in the same edition.

### Example

```sql
SELECT * FROM api.transport_trip_patterns('trenitalia',:version,ARRAY['01']);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/03-transports.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:transports.trips`](table-transports-trips.md), [`table:transports.versions`](table-transports-versions.md)

## Connections

- Calls (inferred) · [`routine:transports.check_ids(text[])`](routine-transports-check-ids-b99365349c.md), [`routine:transports.exact(text,text)`](routine-transports-exact-8d7510359e.md)
- Reads (inferred) · [`table:transports.trips`](table-transports-trips.md)
