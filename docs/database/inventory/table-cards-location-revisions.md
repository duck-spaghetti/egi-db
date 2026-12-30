# cards.location_revisions

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Facility fields, independent of addresses or reviewed coordinates.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `kind` | `text` | yes | generated 'location'::text | Discriminator constrained to the supported kinds in this domain. |
| `location_type` | `text` | yes |  | Kind of facility, independent of service delivery. |
| `accessibility` | `text` | yes |  | Original accessibility information. |

## Keys and rules

- `location_revisions_pkey` · `PRIMARY KEY (revision_id)`
- `location_revisions_revision_id_kind_fkey` · `FOREIGN KEY (revision_id, kind) REFERENCES cards.entity_revisions(revision_id, kind)`
  - 0..1 children to 0..1 parent · [`table:cards.entity_revisions`](table-cards-entity-revisions.md)
- `location_revisions_pkey` · `CREATE UNIQUE INDEX location_revisions_pkey ON cards.location_revisions USING btree (revision_id)`

## Connections

- Target of reads (inferred) · [`routine:cards.one_subtype()`](routine-cards-one-subtype-694809c311.md), [`routine:catalogue.places(jsonb,uuid,uuid,boolean)`](routine-catalogue-places-f78287aa35.md), [`routine:hsds.graph(jsonb)`](routine-hsds-graph-f640ecc1dd.md), [`routine:hsds.project(jsonb,text,uuid,uuid,uuid,uuid)`](routine-hsds-project-16f1207555.md)
- Target of references (catalogue) · [`constraint:cards.addresses.addresses_revision_id_fkey`](table-cards-addresses.md), [`constraint:cards.service_at_location.service_at_location_location_revision_fkey`](table-cards-service-at-location.md)
- Target of writes (inferred) · [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md)
