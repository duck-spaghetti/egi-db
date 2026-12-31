# cards.save(text,uuid,uuid,text,uuid,jsonb,text)

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Validate a private card body and retain typed facts under an immutable revision.

**routine** · internal · `006_cards`

`(context text, resource uuid, who uuid, subtype text, base uuid, doc jsonb, note text) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:cards.capture_components(uuid,uuid,jsonb)`](routine-cards-capture-components-886c4837a3.md), [`routine:cards.elements(jsonb,integer)`](routine-cards-elements-7875d88ecd.md), [`routine:cards.require_reference(uuid,text,uuid,uuid,text)`](routine-cards-require-reference-76099f5a89.md), [`routine:cards.save_addresses(uuid,jsonb)`](routine-cards-save-addresses-926b959028.md), [`routine:cards.save_locations(uuid,uuid,uuid,text,uuid,jsonb)`](routine-cards-save-locations-b5381f87d9.md), [`routine:i18n.unit(uuid,text,text,text)`](routine-i18n-unit-a9682aeeed.md)
- Reads (inferred) · [`table:cards.organization_links`](table-cards-organization-links.md)
- Target of calls (inferred) · [`routine:catalogue.corrected(uuid,uuid,uuid,jsonb,jsonb,uuid[],text)`](routine-catalogue-corrected-fec44733b7.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
- Writes (inferred) · [`table:cards.entities`](table-cards-entities.md), [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.location_revisions`](table-cards-location-revisions.md), [`table:cards.organization_links`](table-cards-organization-links.md), [`table:cards.organization_revisions`](table-cards-organization-revisions.md), [`table:cards.revision_territories`](table-cards-revision-territories.md), [`table:cards.service_contact_links`](table-cards-service-contact-links.md), [`table:cards.service_languages`](table-cards-service-languages.md), [`table:cards.service_revisions`](table-cards-service-revisions.md), [`table:i18n.revision_content_links`](table-i18n-revision-content-links.md), [`table:taxonomy.assignments`](table-taxonomy-assignments.md)
