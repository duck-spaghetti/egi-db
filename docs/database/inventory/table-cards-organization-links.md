# cards.organization_links

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Ordered provider, host or other organization association.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `organization_revision` | `uuid` | no |  | Exact organization version for this relationship. |
| `role` | `text` | no |  | Explicit relationship code, such as provider or host. |
| `ordinal` | `integer` | no |  | One-based position in the ordered collection. |

## Keys and rules

- `organization_links_ordinal_check` · `CHECK ((ordinal > 0))`
- `organization_links_organization_revision_fkey` · `FOREIGN KEY (organization_revision) REFERENCES cards.organization_revisions(revision_id)`
  - 0..many children to 1 parent · [`table:cards.organization_revisions`](table-cards-organization-revisions.md)
- `organization_links_pkey` · `PRIMARY KEY (revision_id, organization_revision, role)`
- `organization_links_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES cards.entity_revisions(revision_id)`
  - 0..many children to 1 parent · [`table:cards.entity_revisions`](table-cards-entity-revisions.md)
- `organization_links_revision_id_ordinal_key` · `UNIQUE (revision_id, ordinal)`
- `organization_links_role_check` · `CHECK (access.has_text(role))`
- `organization_links_pkey` · `CREATE UNIQUE INDEX organization_links_pkey ON cards.organization_links USING btree (revision_id, organization_revision, role)`
- `organization_links_revision_id_ordinal_key` · `CREATE UNIQUE INDEX organization_links_revision_id_ordinal_key ON cards.organization_links USING btree (revision_id, ordinal)`
- `provider_references` · `CREATE INDEX provider_references ON cards.organization_links USING btree (organization_revision)`

## Connections

- Target of reads (catalogue) · [`view:catalogue.shared_entities`](view-catalogue-shared-entities.md)
- Target of reads (inferred) · [`routine:cards.closure(uuid)`](routine-cards-closure-b1d343c260.md), [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md), [`routine:catalogue.organizations(jsonb,uuid)`](routine-catalogue-organizations-98c68d567b.md), [`routine:hsds.graph(jsonb)`](routine-hsds-graph-f640ecc1dd.md)
- Target of writes (inferred) · [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md)
