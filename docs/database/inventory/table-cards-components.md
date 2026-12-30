# cards.components

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Stable common or site-specific fact identity and position.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `component_id` | `uuid` | no |  | Stable component identifier within a revision. |
| `binding_id` | `uuid` | yes |  | Service-to-location binding key. Null on a common service fact. |
| `field` | `text` | no |  | Field path within the described entity. |
| `ordinal` | `integer` | no |  | One-based position in the ordered collection. |

## Keys and rules

- `components_field_check` · `CHECK ((field = ANY (ARRAY['contacts'::text, 'schedules'::text, 'prestations'::text, 'conditions'::text, 'costs'::text, 'directions'::text])))`
- `components_ordinal_check` · `CHECK (((ordinal >= 1) AND (ordinal <= 250)))`
- `components_pkey` · `PRIMARY KEY (revision_id, component_id)`
- `components_revision_id_binding_id_field_ordinal_key` · `UNIQUE NULLS NOT DISTINCT (revision_id, binding_id, field, ordinal)`
- `components_revision_id_binding_id_fkey` · `FOREIGN KEY (revision_id, binding_id) REFERENCES cards.service_at_location(revision_id, binding_id)`
  - 0..many children to 0..1 parent · [`table:cards.service_at_location`](table-cards-service-at-location.md)
- `components_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES cards.entity_revisions(revision_id)`
  - 0..many children to 1 parent · [`table:cards.entity_revisions`](table-cards-entity-revisions.md)
- `components_pkey` · `CREATE UNIQUE INDEX components_pkey ON cards.components USING btree (revision_id, component_id)`
- `components_revision_id_binding_id_field_ordinal_key` · `CREATE UNIQUE INDEX components_revision_id_binding_id_field_ordinal_key ON cards.components USING btree (revision_id, binding_id, field, ordinal) NULLS NOT DISTINCT`

## Connections

- Target of reads (inferred) · [`routine:cards.schedule_set(uuid,uuid,text,uuid)`](routine-cards-schedule-set-9102281b0a.md), [`routine:catalogue.contacts(jsonb,uuid,uuid,uuid,boolean)`](routine-catalogue-contacts-1bd7eba4db.md), [`routine:catalogue.weekly(uuid,uuid,jsonb)`](routine-catalogue-weekly-9d13a0a893.md)
- Target of references (catalogue) · [`constraint:cards.access_conditions.access_conditions_revision_id_component_id_fkey`](table-cards-access-conditions.md), [`constraint:cards.contact_entries.contact_entries_revision_id_component_id_fkey`](table-cards-contact-entries.md), [`constraint:cards.costs.costs_revision_id_component_id_fkey`](table-cards-costs.md), [`constraint:cards.directions.directions_revision_id_component_id_fkey`](table-cards-directions.md), [`constraint:cards.offering_facts.offering_facts_revision_id_component_id_fkey`](table-cards-offering-facts.md), [`constraint:cards.schedules.schedules_revision_id_component_id_fkey`](table-cards-schedules.md)
- Target of writes (inferred) · [`routine:cards.capture_components(uuid,uuid,jsonb)`](routine-cards-capture-components-886c4837a3.md)
