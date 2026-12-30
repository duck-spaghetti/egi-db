# ai.configurations

[Home](../../README.md) · [Domain](../../domains/ai.md) · [Contract](../../contracts/ai.md) · [Index](inventory-ai.md)

Immutable operator-approved model, token bounds and price schedule. No credentials.

**table** · internal · `008_ai`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Protect job inputs. Keep reservation and charge history through retries.

Restrict payloads, leases, charges and redaction information to authorized actors. No provider credentials belong here.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `configuration_id` | `uuid` | no | gen_random_uuid() | Exact immutable model and cost configuration. |
| `version` | `text` | no |  | Operator-approved configuration label. |
| `model` | `text` | no |  | Non-secret model identifier used for this configuration. |
| `max_input` | `integer` | no |  | Approved upper bound for input tokens per call. |
| `max_output` | `integer` | no |  | Approved upper bound for generated tokens per call. |
| `input_rate` | `bigint` | no |  | Uncached input charge in micro-USD per million tokens. |
| `output_rate` | `bigint` | no |  | Output charge in micro-USD per million tokens. |
| `cached_rate` | `bigint` | no |  | Cached input charge in micro-USD per million tokens. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `configurations_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `configurations_check` · `CHECK (((cached_rate >= 0) AND (cached_rate <= input_rate)))`
- `configurations_input_rate_check` · `CHECK (((input_rate >= 0) AND (input_rate <= '1000000000000'::bigint)))`
- `configurations_max_input_check` · `CHECK (((max_input >= 1) AND (max_input <= 10000000)))`
- `configurations_max_output_check` · `CHECK (((max_output >= 1) AND (max_output <= 10000000)))`
- `configurations_model_check` · `CHECK (access.has_text(model))`
- `configurations_output_rate_check` · `CHECK (((output_rate >= 0) AND (output_rate <= '1000000000000'::bigint)))`
- `configurations_pkey` · `PRIMARY KEY (configuration_id)`
- `configurations_version_check` · `CHECK (access.has_text(version))`
- `configurations_version_key` · `UNIQUE (version)`
- `configurations_pkey` · `CREATE UNIQUE INDEX configurations_pkey ON ai.configurations USING btree (configuration_id)`
- `configurations_version_key` · `CREATE UNIQUE INDEX configurations_version_key ON ai.configurations USING btree (version)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON ai.configurations FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.ai_budget()`](routine-api-ai-budget-3e5a82f479.md), [`routine:api.ai_claim(uuid)`](routine-api-ai-claim-52bf9f3055.md), [`routine:api.ai_dispatch(uuid,uuid)`](routine-api-ai-dispatch-7eb757fb13.md), [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:api.ai_reconcile(uuid,jsonb,text)`](routine-api-ai-reconcile-e7ac9f17fb.md)
- Write · [`routine:api.ai_configure(uuid,text,text,jsonb,boolean)`](routine-api-ai-configure-d8c6cfe68a.md)

## Connections

- Target of mentions (inferred) · [`routine:ai.settle(ai.jobs,jsonb,uuid,text)`](routine-ai-settle-9df71862ea.md)
- Target of reads (inferred) · [`routine:ai.settle(ai.jobs,jsonb,uuid,text)`](routine-ai-settle-9df71862ea.md), [`routine:api.ai_budget()`](routine-api-ai-budget-3e5a82f479.md), [`routine:api.ai_claim(uuid)`](routine-api-ai-claim-52bf9f3055.md), [`routine:api.ai_dispatch(uuid,uuid)`](routine-api-ai-dispatch-7eb757fb13.md)
- Target of references (catalogue) · [`constraint:ai.events.events_configuration_id_fkey`](table-ai-events.md), [`constraint:ai.jobs.jobs_configuration_id_fkey`](table-ai-jobs.md), [`constraint:ai.settings.settings_configuration_id_fkey`](table-ai-settings.md)
- Target of writes (inferred) · [`routine:api.ai_configure(uuid,text,text,jsonb,boolean)`](routine-api-ai-configure-d8c6cfe68a.md)
