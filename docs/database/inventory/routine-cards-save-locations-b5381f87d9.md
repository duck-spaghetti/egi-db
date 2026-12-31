# cards.save_locations(uuid,uuid,uuid,text,uuid,jsonb)

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Resolve each delivery site and persist its exact place revision and specific overrides.

**routine** · internal · `006_cards`

`(rev uuid, prior_rev uuid, who uuid, context text, resource uuid, places jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:cards.capture_components(uuid,uuid,jsonb)`](routine-cards-capture-components-886c4837a3.md), [`routine:cards.elements(jsonb,integer)`](routine-cards-elements-7875d88ecd.md), [`routine:cards.require_reference(uuid,text,uuid,uuid,text)`](routine-cards-require-reference-76099f5a89.md)
- Reads (inferred) · [`table:cards.service_at_location`](table-cards-service-at-location.md)
- Target of calls (inferred) · [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md)
- Writes (inferred) · [`table:cards.service_at_location`](table-cards-service-at-location.md)
