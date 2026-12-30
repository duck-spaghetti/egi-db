# cards.access_conditions

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

A typed admission or audience condition.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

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

## Connections

- Target of writes (inferred) · [`routine:cards.capture_components(uuid,uuid,jsonb)`](routine-cards-capture-components-886c4837a3.md)
