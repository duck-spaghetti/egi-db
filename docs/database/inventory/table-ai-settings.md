# ai.settings

[Home](../../README.md) · [Domain](../../domains/ai.md) · [Contract](../../contracts/ai.md) · [Index](inventory-ai.md)

Single active configuration pointer and dispatch enablement.

**table** · internal · `008_ai`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Protect job inputs. Keep reservation and charge history through retries.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `singleton` | `boolean` | no | true | At most one currently selected configuration. |
| `configuration_id` | `uuid` | no |  | Exact immutable model and cost configuration. |
| `enabled` | `boolean` | no |  | Whether the binding is effective. |
| `changed_at` | `timestamp with time zone` | no | clock_timestamp() | Instant of the most recent decision. |

## Keys and rules

- `settings_configuration_id_fkey` · `FOREIGN KEY (configuration_id) REFERENCES ai.configurations(configuration_id)`
  - 0..many children to 1 parent · [`table:ai.configurations`](table-ai-configurations.md)
- `settings_pkey` · `PRIMARY KEY (singleton)`
- `settings_singleton_check` · `CHECK (singleton)`
- `settings_pkey` · `CREATE UNIQUE INDEX settings_pkey ON ai.settings USING btree (singleton)`

## Connections

- Target of reads (inferred) · [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md), [`routine:api.ai_budget()`](routine-api-ai-budget-3e5a82f479.md), [`routine:api.ai_configure(uuid,text,text,jsonb,boolean)`](routine-api-ai-configure-d8c6cfe68a.md), [`routine:api.ai_request(uuid,uuid,uuid)`](routine-api-ai-request-d5a54343f0.md)
- Target of writes (inferred) · [`routine:api.ai_configure(uuid,text,text,jsonb,boolean)`](routine-api-ai-configure-d8c6cfe68a.md)
