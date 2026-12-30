# ai.budget_periods

[Home](../../README.md) · [Domain](../../domains/ai.md) · [Contract](../../contracts/ai.md) · [Index](inventory-ai.md)

Global UTC calendar month ledger with separate outstanding and settled amounts.

**table** · internal · `008_ai`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Protect job inputs. Keep reservation and charge history through retries.

Restrict payloads, leases, charges and redaction information to authorized actors. No provider credentials belong here.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `month` | `date` | no |  | UTC month of reservation, identified by its first day. |
| `ceiling` | `bigint` | no | 10000000 | Maximum combined commitments in micro-USD for the UTC month. |
| `reserved` | `bigint` | no | 0 | Unsettled maximum charges in micro-USD, including uncertain requests. |
| `committed` | `bigint` | no | 0 | Settled charges in micro-USD. |

## Keys and rules

- `budget_periods_ceiling_check` · `CHECK ((ceiling = 10000000))`
- `budget_periods_check` · `CHECK (((committed + reserved) <= ceiling))`
- `budget_periods_committed_check` · `CHECK ((committed >= 0))`
- `budget_periods_month_check` · `CHECK ((EXTRACT(day FROM month) = (1)::numeric))`
- `budget_periods_pkey` · `PRIMARY KEY (month)`
- `budget_periods_reserved_check` · `CHECK ((reserved >= 0))`
- `budget_periods_pkey` · `CREATE UNIQUE INDEX budget_periods_pkey ON ai.budget_periods USING btree (month)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.ai_budget()`](routine-api-ai-budget-3e5a82f479.md)
- Write · [`routine:api.ai_dispatch(uuid,uuid)`](routine-api-ai-dispatch-7eb757fb13.md), [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:api.ai_reconcile(uuid,jsonb,text)`](routine-api-ai-reconcile-e7ac9f17fb.md)

## Connections

- Target of reads (inferred) · [`routine:api.ai_budget()`](routine-api-ai-budget-3e5a82f479.md)
- Target of references (catalogue) · [`constraint:ai.budget_reservations.budget_reservations_month_fkey`](table-ai-budget-reservations.md)
- Target of writes (inferred) · [`routine:ai.settle(ai.jobs,jsonb,uuid,text)`](routine-ai-settle-9df71862ea.md), [`routine:api.ai_dispatch(uuid,uuid)`](routine-api-ai-dispatch-7eb757fb13.md)
