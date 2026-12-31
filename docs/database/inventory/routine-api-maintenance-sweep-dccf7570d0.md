# api.maintenance_sweep(integer,boolean)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/operations.md) · [Index](inventory-api.md)

Inspect or retire bounded batches of expired private data and uncertain work.

**routine** · installed, consumer migration planned · `013_operations`

`(p_limit integer DEFAULT 500, p_apply boolean DEFAULT false) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_maintenance EXECUTE

## Caller contract

Connect through `egi_maintenance`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

Dry-run first. Pass true to apply one bounded batch per class. Invalid limits raise 22023. Repeat until no further rows are eligible.

### Example

```sql
SELECT * FROM api.maintenance_sweep(100,false);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/10-moderation.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:catalogue.submissions`](table-catalogue-submissions.md), [`table:geo.geocoding_cache`](table-geo-geocoding-cache.md)
- Write · [`table:access.events`](table-access-events.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:catalogue.submissions`](table-catalogue-submissions.md), [`table:geo.geocoding_cache`](table-geo-geocoding-cache.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md)
- Reads (inferred) · [`table:access.request_actors`](table-access-request-actors.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:catalogue.submissions`](table-catalogue-submissions.md), [`table:geo.geocoding_cache`](table-geo-geocoding-cache.md)
- Writes (inferred) · [`table:access.events`](table-access-events.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:catalogue.submissions`](table-catalogue-submissions.md), [`table:geo.geocoding_cache`](table-geo-geocoding-cache.md)
