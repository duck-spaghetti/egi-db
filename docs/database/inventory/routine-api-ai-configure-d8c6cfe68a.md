# api.ai_configure(uuid,text,text,jsonb,boolean)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Install and select reviewed token ceilings and rates against the previous configuration.

**routine** · installed, consumer migration planned · `008_ai`

`(p_expected uuid, p_version text, p_model text, p_limits jsonb, p_enabled boolean) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_maintenance EXECUTE

## Caller contract

Connect through `egi_maintenance`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

Record an immutable configuration and change its pointer. A stale expected configuration must be refreshed before a new decision.

### Example

```sql
SELECT * FROM api.ai_configure(:previous,'test-1','fixture','{"max_input":1000,"max_output":1000,"input_rate":1000000,"output_rate":2000000,"cached_rate":500000}',true);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/08-ai.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:ai.settings`](table-ai-settings.md)
- Write · [`table:ai.configurations`](table-ai-configurations.md), [`table:ai.events`](table-ai-events.md), [`table:ai.settings`](table-ai-settings.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md)
- Reads (inferred) · [`table:ai.settings`](table-ai-settings.md)
- Writes (inferred) · [`table:ai.configurations`](table-ai-configurations.md), [`table:ai.events`](table-ai-events.md), [`table:ai.settings`](table-ai-settings.md)
