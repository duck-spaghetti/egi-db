# cards.entities

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

One stable typed entity identity with no global current head.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `entity_id` | `uuid` | no | gen_random_uuid() | Stable typed entity, independent of the selected revision. |
| `kind` | `text` | no |  | Discriminator constrained to the supported kinds in this domain. |
| `created_by` | `uuid` | no |  | Creating actor. The first invitation is issued by the administrator before an actor exists. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `entities_created_by_fkey` · `FOREIGN KEY (created_by) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `entities_entity_id_kind_key` · `UNIQUE (entity_id, kind)`
- `entities_kind_check` · `CHECK ((kind = ANY (ARRAY['organization'::text, 'location'::text, 'service'::text])))`
- `entities_pkey` · `PRIMARY KEY (entity_id)`
- `entities_entity_id_kind_key` · `CREATE UNIQUE INDEX entities_entity_id_kind_key ON cards.entities USING btree (entity_id, kind)`
- `entities_pkey` · `CREATE UNIQUE INDEX entities_pkey ON cards.entities USING btree (entity_id)`

## Connections

- Target of references (catalogue) · [`constraint:cards.entity_revisions.entity_revisions_entity_id_kind_fkey`](table-cards-entity-revisions.md), [`constraint:i18n.content_units.wording_entity`](table-i18n-content-units.md)
- Target of writes (inferred) · [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md)
