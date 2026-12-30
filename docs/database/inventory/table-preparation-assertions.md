# preparation.assertions

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

One literal claim supported by a precise passage.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep frozen members and their evidence while referenced. Recovery creates new work.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `assertion_id` | `uuid` | no | gen_random_uuid() | Documentary claim tied to a locator. |
| `locator_id` | `uuid` | no |  | Verifiable byte span in an exact original or extraction. |
| `field` | `text` | no |  | Field path within the described entity. |
| `literal` | `jsonb` | no |  | Source claim before interpretation or editorial correction. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |

## Keys and rules

- `assertions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `assertions_field_check` · `CHECK (access.has_text(field))`
- `assertions_locator_id_fkey` · `FOREIGN KEY (locator_id) REFERENCES preparation.locators(locator_id)`
  - 0..many children to 1 parent · [`table:preparation.locators`](table-preparation-locators.md)
- `assertions_pkey` · `PRIMARY KEY (assertion_id)`
- `assertions_pkey` · `CREATE UNIQUE INDEX assertions_pkey ON preparation.assertions USING btree (assertion_id)`

## Connections

- Target of reads (inferred) · [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md), [`routine:api.ai_read(uuid,uuid,integer)`](routine-api-ai-read-d3e87e6658.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.preparation_passage(uuid,uuid)`](routine-api-preparation-passage-001998925f.md), [`routine:preparation.assertion_source(uuid,uuid,boolean)`](routine-preparation-assertion-source-d46a87c09e.md)
- Target of references (catalogue) · [`constraint:ai.jobs.jobs_assertion_id_fkey`](table-ai-jobs.md), [`constraint:cards.value_evidence.value_evidence_assertion_id_fkey`](table-cards-value-evidence.md)
- Target of writes (inferred) · [`routine:preparation.observe(uuid,uuid,uuid,uuid,uuid,uuid,integer,jsonb,bytea,text,text,jsonb,text)`](routine-preparation-observe-0c0f22df42.md)
