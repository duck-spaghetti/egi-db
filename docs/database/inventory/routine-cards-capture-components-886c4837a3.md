# cards.capture_components(uuid,uuid,jsonb)

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Persist typed details associated with the whole revision or an exact site binding.

**routine** · internal · `006_cards`

`(rev uuid, binding uuid, facts jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:cards.elements(jsonb,integer)`](routine-cards-elements-7875d88ecd.md), [`routine:cards.hours(uuid,uuid,jsonb)`](routine-cards-hours-4363f6dec7.md)
- Target of calls (inferred) · [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md), [`routine:cards.save_locations(uuid,uuid,uuid,text,uuid,jsonb)`](routine-cards-save-locations-b5381f87d9.md)
- Writes (inferred) · [`table:cards.access_conditions`](table-cards-access-conditions.md), [`table:cards.components`](table-cards-components.md), [`table:cards.contact_entries`](table-cards-contact-entries.md), [`table:cards.costs`](table-cards-costs.md), [`table:cards.directions`](table-cards-directions.md), [`table:cards.offering_facts`](table-cards-offering-facts.md)
