# i18n.revision_content_links

[Home](../../README.md) · [Domain](../../domains/i18n.md) · [Contract](../../contracts/cards.md) · [Index](inventory-i18n.md)

Field-to-original mapping for exact translation reuse.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Retain the original text. Obsolete translations cannot silently replace a new source.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `field` | `text` | no |  | Field path within the described entity. |
| `content_id` | `uuid` | no |  | Identity of verified bytes inside a sharing domain. |

## Keys and rules

- `revision_content_links_content_id_fkey` · `FOREIGN KEY (content_id) REFERENCES i18n.content_units(content_id)`
  - 0..many children to 1 parent · [`table:i18n.content_units`](table-i18n-content-units.md)
- `revision_content_links_pkey` · `PRIMARY KEY (revision_id, field)`
- `revision_content_links_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES cards.entity_revisions(revision_id)`
  - 0..many children to 1 parent · [`table:cards.entity_revisions`](table-cards-entity-revisions.md)
- `original_versions` · `CREATE INDEX original_versions ON i18n.revision_content_links USING btree (content_id, revision_id)`
- `revision_content_links_pkey` · `CREATE UNIQUE INDEX revision_content_links_pkey ON i18n.revision_content_links USING btree (revision_id, field)`

## Connections

- Target of reads (inferred) · [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md), [`routine:catalogue.refresh_requests(uuid)`](routine-catalogue-refresh-requests-3e1608131c.md), [`routine:catalogue.wording(jsonb,uuid)`](routine-catalogue-wording-2f9b14112b.md)
- Target of writes (inferred) · [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md)
