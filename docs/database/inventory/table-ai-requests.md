# ai.requests

[Home](../../README.md) · [Domain](../../domains/ai.md) · [Contract](../../contracts/ai.md) · [Index](inventory-ai.md)

Retry key for a request or explicitly reused eligible job.

**table** · internal · `008_ai`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Protect job inputs. Keep reservation and charge history through retries.

Restrict payloads, leases, charges and redaction information to authorized actors. No provider credentials belong here.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `request_key` | `uuid` | no |  | Caller-assigned retry identifier within the actor and target. |
| `job_id` | `uuid` | no |  | Durable AI job identity, absent for ordinary interpretations. |
| `assertion_id` | `uuid` | no |  | Documentary claim tied to a locator. |

## Keys and rules

- `requests_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `requests_job_id_fkey` · `FOREIGN KEY (job_id) REFERENCES ai.jobs(job_id)`
  - 0..many children to 1 parent · [`table:ai.jobs`](table-ai-jobs.md)
- `requests_pkey` · `PRIMARY KEY (preparation_id, actor_id, request_key)`
- `requests_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES preparation.preparations(preparation_id)`
  - 0..many children to 1 parent · [`table:preparation.preparations`](table-preparation-preparations.md)
- `requests_pkey` · `CREATE UNIQUE INDEX requests_pkey ON ai.requests USING btree (preparation_id, actor_id, request_key)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.ai_request(uuid,uuid,uuid)`](routine-api-ai-request-d5a54343f0.md)
- Write · [`routine:api.ai_request(uuid,uuid,uuid)`](routine-api-ai-request-d5a54343f0.md)

## Connections

- Target of mentions (inferred) · [`routine:api.ai_request(uuid,uuid,uuid)`](routine-api-ai-request-d5a54343f0.md)
- Target of reads (inferred) · [`routine:api.ai_request(uuid,uuid,uuid)`](routine-api-ai-request-d5a54343f0.md)
- Target of writes (inferred) · [`routine:api.ai_request(uuid,uuid,uuid)`](routine-api-ai-request-d5a54343f0.md)
