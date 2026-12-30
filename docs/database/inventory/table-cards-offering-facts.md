# cards.offering_facts

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Declared prestation and namespace-preserving source codes.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `component_id` | `uuid` | no |  | Stable component identifier within a revision. |
| `code` | `text` | no |  | Stable machine-readable code in this scope. |
| `label` | `text` | yes |  | Human-readable label as supplied. |
| `original_codes` | `text[]` | no | '{}'::text[] | Original producer codes without label-based inference. |
| `uncertain` | `boolean` | no |  | True when the assertion is qualified or uncertain. |

## Keys and rules

- `offering_facts_code_check` · `CHECK (access.has_text(code))`
- `offering_facts_pkey` · `PRIMARY KEY (revision_id, component_id)`
- `offering_facts_revision_id_component_id_fkey` · `FOREIGN KEY (revision_id, component_id) REFERENCES cards.components(revision_id, component_id)`
  - 0..1 children to 1 parent · [`table:cards.components`](table-cards-components.md)
- `offering_facts_pkey` · `CREATE UNIQUE INDEX offering_facts_pkey ON cards.offering_facts USING btree (revision_id, component_id)`

## Connections

- Target of writes (inferred) · [`routine:cards.capture_components(uuid,uuid,jsonb)`](routine-cards-capture-components-886c4837a3.md)
