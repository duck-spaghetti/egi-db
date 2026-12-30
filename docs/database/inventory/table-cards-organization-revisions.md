# cards.organization_revisions

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Organization-only fields for one typed revision.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `kind` | `text` | yes | generated 'organization'::text | Discriminator constrained to the supported kinds in this domain. |
| `organization_type` | `text` | yes |  | Organization form or category, if supplied. |
| `website` | `text` | yes |  | Supplied website, absent if unknown. |
| `tax_identifier` | `text` | yes |  | Optional private fiscal identifier. Omit from public presentation. |

## Keys and rules

- `organization_revisions_pkey` · `PRIMARY KEY (revision_id)`
- `organization_revisions_revision_id_kind_fkey` · `FOREIGN KEY (revision_id, kind) REFERENCES cards.entity_revisions(revision_id, kind)`
  - 0..1 children to 0..1 parent · [`table:cards.entity_revisions`](table-cards-entity-revisions.md)
- `organization_revisions_pkey` · `CREATE UNIQUE INDEX organization_revisions_pkey ON cards.organization_revisions USING btree (revision_id)`

## Connections

- Target of reads (inferred) · [`routine:cards.one_subtype()`](routine-cards-one-subtype-694809c311.md), [`routine:catalogue.organizations(jsonb,uuid)`](routine-catalogue-organizations-98c68d567b.md), [`routine:hsds.project(jsonb,text,uuid,uuid,uuid,uuid)`](routine-hsds-project-16f1207555.md)
- Target of references (catalogue) · [`constraint:cards.organization_links.organization_links_organization_revision_fkey`](table-cards-organization-links.md)
- Target of writes (inferred) · [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md)
