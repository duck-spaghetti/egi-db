# cards.eligible(uuid)

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Check whether a typed revision is suitable for catalogue selection.

**routine** · internal · `006_cards`

`(rev uuid) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:cards.components`](table-cards-components.md), [`table:cards.contact_entries`](table-cards-contact-entries.md), [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:cards.service_contact_links`](table-cards-service-contact-links.md), [`table:cards.service_revisions`](table-cards-service-revisions.md)
- Target of calls (inferred) · [`routine:catalogue.corrected(uuid,uuid,uuid,jsonb,jsonb,uuid[],text)`](routine-catalogue-corrected-fec44733b7.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
