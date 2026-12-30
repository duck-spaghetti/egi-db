# sources.intents

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

Durable original or extraction request with lifecycle and replay receipt.

**table** · internal · `004_sources`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Originals follow scoped retention and suppression rules. Backups and live uses fence deletion.

Treat receipts, paths, original bytes and independent registry data as private. Check the exact source grant.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `operation_id` | `uuid` | no | gen_random_uuid() | Durable request identity, committed before external work. |
| `source_id` | `uuid` | no |  | Registered origin of the material. |
| `actor_id` | `uuid` | no |  | Human or registered service actor responsible for this action. |
| `request_key` | `uuid` | no |  | Caller-assigned retry identifier within the actor and target. |
| `operation` | `text` | no |  | Original capture or an extraction of an existing capture. |
| `body` | `jsonb` | no |  | Original validated request for exact replay comparison. |
| `status` | `text` | no | 'pending'::text | Current lifecycle state. |
| `origin_xid` | `xid8` | no | pg_current_xact_id() | Full PostgreSQL transaction identifier of the creating operation. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `descriptor` | `jsonb` | yes |  | Verified storage reference, only after completion. |
| `receipt` | `jsonb` | yes |  | Immutable result for an accepted request. Absent before completion. |
| `failure` | `text` | yes |  | Safe failure category. No raw exception or bytes. |

## Keys and rules

- `intents_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `intents_actor_id_source_id_request_key_key` · `UNIQUE (actor_id, source_id, request_key)`
- `intents_check` · `CHECK ((((status = 'complete'::text) = (descriptor IS NOT NULL)) AND ((status = 'complete'::text) = (receipt IS NOT NULL))))`
- `intents_check1` · `CHECK (((status = 'failed'::text) = (failure IS NOT NULL)))`
- `intents_failure_check` · `CHECK ((failure = ANY (ARRAY['storage'::text, 'integrity'::text, 'authorization'::text, 'parsing'::text])))`
- `intents_operation_check` · `CHECK ((operation = ANY (ARRAY['original'::text, 'extraction'::text])))`
- `intents_pkey` · `PRIMARY KEY (operation_id)`
- `intents_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)`
  - 0..many children to 1 parent · [`table:sources.registry`](table-sources-registry.md)
- `intents_status_check` · `CHECK ((status = ANY (ARRAY['pending'::text, 'running'::text, 'complete'::text, 'failed'::text])))`
- `intents_actor_id_source_id_request_key_key` · `CREATE UNIQUE INDEX intents_actor_id_source_id_request_key_key ON sources.intents USING btree (actor_id, source_id, request_key)`
- `intents_pkey` · `CREATE UNIQUE INDEX intents_pkey ON sources.intents USING btree (operation_id)`
- `reserved_origin` · `CREATE TRIGGER reserved_origin BEFORE INSERT ON sources.intents FOR EACH ROW EXECUTE FUNCTION sources.check_visitor_origin()`
  - [`routine:sources.check_visitor_origin()`](routine-sources-check-visitor-origin-970f64f7ac.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.evidence_begin(uuid,uuid,jsonb)`](routine-api-evidence-begin-d9f7f7e471.md), [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md), [`routine:api.evidence_status(uuid)`](routine-api-evidence-status-8c757aebaa.md), [`routine:api.evidence_step(uuid,text,text)`](routine-api-evidence-step-5745a48a07.md), [`routine:api.operations_queue(integer,integer)`](routine-api-operations-queue-6e448111b1.md)
- Write · [`routine:api.evidence_begin(uuid,uuid,jsonb)`](routine-api-evidence-begin-d9f7f7e471.md), [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md), [`routine:api.evidence_step(uuid,text,text)`](routine-api-evidence-step-5745a48a07.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md)

## Connections

- Target of mentions (inferred) · [`routine:api.evidence_begin(uuid,uuid,jsonb)`](routine-api-evidence-begin-d9f7f7e471.md), [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md), [`routine:api.evidence_status(uuid)`](routine-api-evidence-status-8c757aebaa.md), [`routine:api.evidence_step(uuid,text,text)`](routine-api-evidence-step-5745a48a07.md), [`routine:sources.own_intent(uuid,boolean)`](routine-sources-own-intent-45dea2b64b.md)
- Target of reads (inferred) · [`routine:api.evidence_begin(uuid,uuid,jsonb)`](routine-api-evidence-begin-d9f7f7e471.md), [`routine:api.operations_queue(integer,integer)`](routine-api-operations-queue-6e448111b1.md), [`routine:sources.own_intent(uuid,boolean)`](routine-sources-own-intent-45dea2b64b.md)
- Target of references (catalogue) · [`constraint:sources.acquisitions.acquisitions_operation_id_fkey`](table-sources-acquisitions.md), [`constraint:sources.extractions.extractions_operation_id_fkey`](table-sources-extractions.md)
- Target of writes (inferred) · [`routine:api.evidence_begin(uuid,uuid,jsonb)`](routine-api-evidence-begin-d9f7f7e471.md), [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md), [`routine:api.evidence_step(uuid,text,text)`](routine-api-evidence-step-5745a48a07.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md)
