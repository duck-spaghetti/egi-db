# api.transport_departures(text,text,text[],text[])

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/transports.md) · [Index](inventory-api.md)

Return boarding times grouped by stop, pattern and service for a specific feed edition.

**routine** · installed, consumer migration planned · `003_transports`

`(p_feed text, p_version text, p_stop_ids text[], p_route_ids text[] DEFAULT NULL::text[]) → TABLE(stop_id text, route_id text, direction_id text, headsign text, service_id text, minutes integer[])`

plpgsql · definer · `plan_cache_mode=force_generic_plan, search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_transport_reader EXECUTE

## Caller contract

Connect through `egi_transport_reader`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.

P0002 means missing edition. Zero rows means a valid query without boardings. Repeat against the same immutable pair.

### Example

```sql
SELECT * FROM api.transport_departures('roma_mobilita',concat(repeat('a',64),'-6'),ARRAY['001'],ARRAY['007']);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/03-transports.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:transports.departures`](table-transports-departures.md), [`table:transports.versions`](table-transports-versions.md)

## Connections

- Calls (inferred) · [`routine:transports.check_ids(text[])`](routine-transports-check-ids-b99365349c.md), [`routine:transports.exact(text,text)`](routine-transports-exact-8d7510359e.md)
- Reads (inferred) · [`table:transports.departures`](table-transports-departures.md)
