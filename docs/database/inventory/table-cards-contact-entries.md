# cards.contact_entries

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

One channel and value with explicit visibility intent.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `component_id` | `uuid` | no |  | Stable component identifier within a revision. |
| `channel` | `text` | no |  | Contact channel, independent of visibility. |
| `value` | `text` | no |  | Original contact value. Private by default. |
| `label` | `text` | yes |  | Human-readable label as supplied. |
| `is_public` | `boolean` | no |  | Explicit consent for public presentation, still subject to current restrictions. |

## Keys and rules

- `contact_entries_channel_check` · `CHECK ((channel = ANY (ARRAY['phone'::text, 'whatsapp'::text, 'email'::text, 'web'::text, 'fax'::text, 'sms'::text, 'other'::text])))`
- `contact_entries_pkey` · `PRIMARY KEY (revision_id, component_id)`
- `contact_entries_revision_id_component_id_fkey` · `FOREIGN KEY (revision_id, component_id) REFERENCES cards.components(revision_id, component_id)`
  - 0..1 children to 1 parent · [`table:cards.components`](table-cards-components.md)
- `contact_entries_value_check` · `CHECK ((access.has_text(value) AND (length(value) <= 2048)))`
- `contact_entries_pkey` · `CREATE UNIQUE INDEX contact_entries_pkey ON cards.contact_entries USING btree (revision_id, component_id)`

## Connections

- Target of reads (inferred) · [`routine:ai.mask(text)`](routine-ai-mask-5ef08d5158.md), [`routine:api.contact_protect(uuid,uuid,uuid,uuid,bigint,text)`](routine-api-contact-protect-b80f4e4d2d.md), [`routine:cards.eligible(uuid)`](routine-cards-eligible-3fa6831200.md), [`routine:catalogue.compare(uuid,jsonb)`](routine-catalogue-compare-01ee8a08ae.md), [`routine:catalogue.contacts(jsonb,uuid,uuid,uuid,boolean)`](routine-catalogue-contacts-1bd7eba4db.md)
- Target of references (catalogue) · [`constraint:cards.schedules.schedules_revision_id_contact_id_fkey`](table-cards-schedules.md), [`constraint:cards.service_contact_links.service_contact_links_owner_revision_component_id_fkey`](table-cards-service-contact-links.md)
- Target of writes (inferred) · [`routine:cards.capture_components(uuid,uuid,jsonb)`](routine-cards-capture-components-886c4837a3.md)
