# cards.directions

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

One instruction on how to reach or use the service.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `component_id` | `uuid` | no |  | Stable component identifier within a revision. |
| `description` | `text` | no |  | Optional descriptive text in the original language. |

## Keys and rules

- `directions_description_check` · `CHECK (access.has_text(description))`
- `directions_pkey` · `PRIMARY KEY (revision_id, component_id)`
- `directions_revision_id_component_id_fkey` · `FOREIGN KEY (revision_id, component_id) REFERENCES cards.components(revision_id, component_id)`
  - 0..1 children to 1 parent · [`table:cards.components`](table-cards-components.md)
- `directions_pkey` · `CREATE UNIQUE INDEX directions_pkey ON cards.directions USING btree (revision_id, component_id)`

## Connections

- Target of writes (inferred) · [`routine:cards.capture_components(uuid,uuid,jsonb)`](routine-cards-capture-components-886c4837a3.md)
