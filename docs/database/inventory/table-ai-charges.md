# ai.charges

[Home](../../README.md) · [Domain](../../domains/ai.md) · [Contract](../../contracts/ai.md) · [Index](inventory-ai.md)

At most one known actual charge per reservation, including unusable results.

**table** · internal · `008_ai`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Protect job inputs. Keep reservation and charge history through retries.

Restrict payloads, leases, charges and redaction information to authorized actors. No provider credentials belong here.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `job_id` | `uuid` | no |  | Durable AI job identity, absent for ordinary interpretations. |
| `amount` | `bigint` | no |  | Non-negative micro-USD, rounded upward after applying all token rates. |
| `usage` | `jsonb` | no |  | Verified input, output and cached token counts, optionally reasoning counts. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `charges_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `charges_amount_check` · `CHECK ((amount >= 0))`
- `charges_job_id_fkey` · `FOREIGN KEY (job_id) REFERENCES ai.budget_reservations(job_id)`
  - 0..1 children to 1 parent · [`table:ai.budget_reservations`](table-ai-budget-reservations.md)
- `charges_pkey` · `PRIMARY KEY (job_id)`
- `charges_reason_check` · `CHECK (access.has_text(reason))`
- `charges_pkey` · `CREATE UNIQUE INDEX charges_pkey ON ai.charges USING btree (job_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON ai.charges FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:api.ai_read(uuid,uuid,integer)`](routine-api-ai-read-d3e87e6658.md), [`routine:api.ai_reconcile(uuid,jsonb,text)`](routine-api-ai-reconcile-e7ac9f17fb.md), [`routine:api.operations_queue(integer,integer)`](routine-api-operations-queue-6e448111b1.md)
- Write · [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:api.ai_reconcile(uuid,jsonb,text)`](routine-api-ai-reconcile-e7ac9f17fb.md)

## Connections

- Target of mentions (inferred) · [`routine:ai.settle(ai.jobs,jsonb,uuid,text)`](routine-ai-settle-9df71862ea.md)
- Target of reads (inferred) · [`routine:ai.settle(ai.jobs,jsonb,uuid,text)`](routine-ai-settle-9df71862ea.md), [`routine:api.ai_read(uuid,uuid,integer)`](routine-api-ai-read-d3e87e6658.md), [`routine:api.ai_reconcile(uuid,jsonb,text)`](routine-api-ai-reconcile-e7ac9f17fb.md), [`routine:api.operations_queue(integer,integer)`](routine-api-operations-queue-6e448111b1.md)
- Target of writes (inferred) · [`routine:ai.settle(ai.jobs,jsonb,uuid,text)`](routine-ai-settle-9df71862ea.md)
