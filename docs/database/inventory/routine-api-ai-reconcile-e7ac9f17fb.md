# api.ai_reconcile(uuid,jsonb,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Settle one uncertain charge from attributable, verified usage evidence.

**routine** · installed, consumer migration planned · `008_ai`

`(p_job uuid, p_usage jsonb, p_reason text) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_maintenance EXECUTE

## Caller contract

Connect through `egi_maintenance`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

Resolve an uncertain charge once under operator authority. Repeat only with the verified usage. A financial receipt cannot publish output.

### Example

```sql
SELECT * FROM api.ai_reconcile(:job,:verified_usage,'Verified provider receipt');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/08-ai.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:ai.budget_reservations`](table-ai-budget-reservations.md), [`table:ai.charges`](table-ai-charges.md), [`table:ai.configurations`](table-ai-configurations.md), [`table:ai.jobs`](table-ai-jobs.md)
- Write · [`table:ai.budget_periods`](table-ai-budget-periods.md), [`table:ai.charges`](table-ai-charges.md), [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md), [`routine:ai.settle(ai.jobs,jsonb,uuid,text)`](routine-ai-settle-9df71862ea.md)
- Mentions (inferred) · [`table:ai.jobs`](table-ai-jobs.md)
- Reads (inferred) · [`table:ai.charges`](table-ai-charges.md), [`table:ai.jobs`](table-ai-jobs.md)
- Writes (inferred) · [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md)
