# cards.service_contact_links

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Explicit reuse of a contact belonging to a linked organization.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `owner_revision` | `uuid` | no |  | Pinned provider revision owning the reused contact. |
| `component_id` | `uuid` | no |  | Stable component identifier within a revision. |

## Keys and rules

- `service_contact_links_owner_revision_component_id_fkey` · `FOREIGN KEY (owner_revision, component_id) REFERENCES cards.contact_entries(revision_id, component_id)`
  - 0..many children to 1 parent · [`table:cards.contact_entries`](table-cards-contact-entries.md)
- `service_contact_links_pkey` · `PRIMARY KEY (revision_id, owner_revision, component_id)`
- `service_contact_links_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES cards.service_revisions(revision_id)`
  - 0..many children to 1 parent · [`table:cards.service_revisions`](table-cards-service-revisions.md)
- `service_contact_links_pkey` · `CREATE UNIQUE INDEX service_contact_links_pkey ON cards.service_contact_links USING btree (revision_id, owner_revision, component_id)`

## Connections

- Target of reads (inferred) · [`routine:catalogue.contacts(jsonb,uuid,uuid,uuid,boolean)`](routine-catalogue-contacts-1bd7eba4db.md)
- Target of writes (inferred) · [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md)
