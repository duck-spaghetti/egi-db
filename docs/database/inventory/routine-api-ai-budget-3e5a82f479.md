# api.ai_budget()

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Report the current UTC month totals and selected non-secret configuration.

**routine** · installed, consumer migration planned · `008_ai`

`() → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_maintenance EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_maintenance`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Read the current reservation and charge totals under operator or administrator authority. Concurrent reservations can reduce later availability.

### Example

```sql
SELECT * FROM api.ai_budget();
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/08-ai.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:ai.budget_periods`](table-ai-budget-periods.md), [`table:ai.configurations`](table-ai-configurations.md), [`table:ai.settings`](table-ai-settings.md)

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md)
- Reads (inferred) · [`table:ai.budget_periods`](table-ai-budget-periods.md), [`table:ai.configurations`](table-ai-configurations.md), [`table:ai.settings`](table-ai-settings.md)
