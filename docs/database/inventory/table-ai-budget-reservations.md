# ai.budget_reservations

[Home](../../README.md) · [Domain](../../domains/ai.md) · [Contract](../../contracts/ai.md) · [Index](inventory-ai.md)

Exactly one worst-case reservation for a dispatched job.

**table** · internal · `008_ai`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Unknown provider outcomes remain reserved until explicit reconciliation.

Restrict payloads, leases, charges and redaction information to authorized actors. No provider credentials belong here.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `job_id` | `uuid` | no |  | AI interpretation job tied to the exact input and cost configuration. |
| `month` | `date` | no |  | UTC month of reservation, identified by its first day. |
| `amount` | `bigint` | no |  | Non-negative micro-USD, rounded upward after applying all token rates. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `budget_reservations_amount_check` · `CHECK ((amount >= 0))`
- `budget_reservations_job_id_fkey` · `FOREIGN KEY (job_id) REFERENCES ai.jobs(job_id)`
  - 0..1 children to 1 parent · [`table:ai.jobs`](table-ai-jobs.md)
- `budget_reservations_month_fkey` · `FOREIGN KEY (month) REFERENCES ai.budget_periods(month)`
  - 0..many children to 1 parent · [`table:ai.budget_periods`](table-ai-budget-periods.md)
- `budget_reservations_pkey` · `PRIMARY KEY (job_id)`
- `budget_reservations_pkey` · `CREATE UNIQUE INDEX budget_reservations_pkey ON ai.budget_reservations USING btree (job_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON ai.budget_reservations FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:api.ai_reconcile(uuid,jsonb,text)`](routine-api-ai-reconcile-e7ac9f17fb.md), [`routine:api.operations_queue(integer,integer)`](routine-api-operations-queue-6e448111b1.md)
- Write · [`routine:api.ai_dispatch(uuid,uuid)`](routine-api-ai-dispatch-7eb757fb13.md)

## Connections

- Target of mentions (inferred) · [`routine:ai.settle(ai.jobs,jsonb,uuid,text)`](routine-ai-settle-9df71862ea.md)
- Target of reads (inferred) · [`routine:ai.settle(ai.jobs,jsonb,uuid,text)`](routine-ai-settle-9df71862ea.md), [`routine:api.operations_queue(integer,integer)`](routine-api-operations-queue-6e448111b1.md)
- Target of references (catalogue) · [`constraint:ai.charges.charges_job_id_fkey`](table-ai-charges.md)
- Target of writes (inferred) · [`routine:api.ai_dispatch(uuid,uuid)`](routine-api-ai-dispatch-7eb757fb13.md)
