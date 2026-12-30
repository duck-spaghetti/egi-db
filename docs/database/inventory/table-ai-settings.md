# ai.settings

[Home](../../README.md) · [Domain](../../domains/ai.md) · [Contract](../../contracts/ai.md) · [Index](inventory-ai.md)

Single active configuration pointer and dispatch enablement.

**table** · internal · `008_ai`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Protect job inputs. Keep reservation and charge history through retries.

Restrict payloads, leases, charges and redaction information to authorized actors. No provider credentials belong here.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `singleton` | `boolean` | no | true | At most one currently selected configuration. |
| `configuration_id` | `uuid` | no |  | Exact immutable model and cost configuration. |
| `enabled` | `boolean` | no |  | Whether AI processing is enabled for the selected configuration. |
| `changed_at` | `timestamp with time zone` | no | clock_timestamp() | Instant of the most recent decision. |

## Keys and rules

- `settings_configuration_id_fkey` · `FOREIGN KEY (configuration_id) REFERENCES ai.configurations(configuration_id)`
  - 0..many children to 1 parent · [`table:ai.configurations`](table-ai-configurations.md)
- `settings_pkey` · `PRIMARY KEY (singleton)`
- `settings_singleton_check` · `CHECK (singleton)`
- `settings_pkey` · `CREATE UNIQUE INDEX settings_pkey ON ai.settings USING btree (singleton)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.ai_budget()`](routine-api-ai-budget-3e5a82f479.md), [`routine:api.ai_claim(uuid)`](routine-api-ai-claim-52bf9f3055.md), [`routine:api.ai_configure(uuid,text,text,jsonb,boolean)`](routine-api-ai-configure-d8c6cfe68a.md), [`routine:api.ai_dispatch(uuid,uuid)`](routine-api-ai-dispatch-7eb757fb13.md), [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:api.ai_heartbeat(uuid,uuid,uuid)`](routine-api-ai-heartbeat-b8f5cdad08.md), [`routine:api.ai_read(uuid,uuid,integer)`](routine-api-ai-read-d3e87e6658.md), [`routine:api.ai_request(uuid,uuid,uuid)`](routine-api-ai-request-d5a54343f0.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md)
- Write · [`routine:api.ai_configure(uuid,text,text,jsonb,boolean)`](routine-api-ai-configure-d8c6cfe68a.md)

## Connections

- Target of reads (inferred) · [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md), [`routine:api.ai_budget()`](routine-api-ai-budget-3e5a82f479.md), [`routine:api.ai_configure(uuid,text,text,jsonb,boolean)`](routine-api-ai-configure-d8c6cfe68a.md), [`routine:api.ai_request(uuid,uuid,uuid)`](routine-api-ai-request-d5a54343f0.md)
- Target of writes (inferred) · [`routine:api.ai_configure(uuid,text,text,jsonb,boolean)`](routine-api-ai-configure-d8c6cfe68a.md)
