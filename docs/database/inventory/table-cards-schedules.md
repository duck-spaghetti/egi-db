# cards.schedules

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Local-clock rule for a service, intake, facility, organization or contact.

**table** · internal · `006_cards`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Immutable revisions preserve explicit clears, sites and evidence for older releases.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `revision_id` | `uuid` | no |  | Identifier of an exact immutable revision. |
| `component_id` | `uuid` | no |  | Stable component identifier within a revision. |
| `scope` | `text` | no |  | Service, intake, organization, location or specific contact. |
| `contact_id` | `uuid` | yes |  | Contact component in this revision. Null for non-contact hours. |
| `timezone` | `text` | no |  | IANA time zone for civil-clock evaluation. |
| `completeness` | `text` | no |  | Whether absence may imply closure instead of an unknown schedule. |
| `valid_from` | `date` | yes |  | Inclusive first effective date. Null for an open start. |
| `valid_to` | `date` | yes |  | Exclusive upper date. Null for an open end. |
| `appointment` | `boolean` | no |  | Whether the provider declares that an appointment is required. |

## Keys and rules

- `schedules_check` · `CHECK (((scope = 'contact'::text) = (contact_id IS NOT NULL)))`
- `schedules_check1` · `CHECK (((valid_to IS NULL) OR (valid_from IS NULL) OR (valid_from < valid_to)))`
- `schedules_completeness_check` · `CHECK ((completeness = ANY (ARRAY['complete'::text, 'partial'::text, 'unknown'::text])))`
- `schedules_pkey` · `PRIMARY KEY (revision_id, component_id)`
- `schedules_revision_id_component_id_fkey` · `FOREIGN KEY (revision_id, component_id) REFERENCES cards.components(revision_id, component_id)`
  - 0..1 children to 1 parent · [`table:cards.components`](table-cards-components.md)
- `schedules_revision_id_contact_id_fkey` · `FOREIGN KEY (revision_id, contact_id) REFERENCES cards.contact_entries(revision_id, component_id)`
  - 0..many children to 0..1 parent · [`table:cards.contact_entries`](table-cards-contact-entries.md)
- `schedules_scope_check` · `CHECK ((scope = ANY (ARRAY['service'::text, 'organization'::text, 'location'::text, 'intake'::text, 'contact'::text])))`
- `schedules_pkey` · `CREATE UNIQUE INDEX schedules_pkey ON cards.schedules USING btree (revision_id, component_id)`

## Connections

- Target of mentions (inferred) · [`routine:cards.open_state(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-open-state-54df405ddd.md)
- Target of reads (inferred) · [`routine:cards.schedule_set(uuid,uuid,text,uuid)`](routine-cards-schedule-set-9102281b0a.md), [`routine:catalogue.weekly(uuid,uuid,jsonb)`](routine-catalogue-weekly-9d13a0a893.md)
- Target of references (catalogue) · [`constraint:cards.schedule_calendar_links.schedule_calendar_links_revision_id_schedule_id_fkey`](table-cards-schedule-calendar-links.md), [`constraint:cards.schedule_days.schedule_days_revision_id_schedule_id_fkey`](table-cards-schedule-days.md)
- Target of writes (inferred) · [`routine:cards.hours(uuid,uuid,jsonb)`](routine-cards-hours-4363f6dec7.md)
