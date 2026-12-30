# cards.access_conditions

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

A typed admission or audience condition.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Immutable revisions preserve explicit clears, sites and evidence for older releases.

The complete body is private. Public output requires an authorized projection, field filtering and current restrictions.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `component_id` | `uuid` | no |  | Stable component identifier within a revision. |
| `condition_type` | `text` | no |  | Type of requirement or intended audience. |
| `code` | `text` | yes |  | Stable machine-readable code in this scope. |
| `label` | `text` | yes |  | Human-readable label as supplied. |
| `scope` | `text` | yes |  | Declared applicability of this fact. |
| `uncertain` | `boolean` | no |  | True when the assertion is qualified or uncertain. |

## Keys and rules

- `access_conditions_condition_type_check` · `CHECK (access.has_text(condition_type))`
- `access_conditions_pkey` · `PRIMARY KEY (revision_id, component_id)`
- `access_conditions_revision_id_component_id_fkey` · `FOREIGN KEY (revision_id, component_id) REFERENCES cards.components(revision_id, component_id)`
  - 0..1 children to 1 parent · [`table:cards.components`](table-cards-components.md)
- `access_conditions_pkey` · `CREATE UNIQUE INDEX access_conditions_pkey ON cards.access_conditions USING btree (revision_id, component_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Write · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md)

## Connections

- Target of writes (inferred) · [`routine:cards.capture_components(uuid,uuid,jsonb)`](routine-cards-capture-components-886c4837a3.md)
