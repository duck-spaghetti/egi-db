# api.contact_protect(uuid,uuid,uuid,uuid,bigint,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/publication.md) · [Index](inventory-api.md)

Hold the normalized number or uncertain phone family at a specific listing version.

**routine** · planned · `011_publication`

`(p_catalogue uuid, p_listing uuid, p_version uuid, p_component uuid, p_expected bigint, p_reason text) → uuid[]`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.protection_contact_keys(text,text,text)`](routine-access-protection-contact-keys-f3524a7337.md), [`routine:cards.closure(uuid)`](routine-cards-closure-b1d343c260.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.invalidate(uuid,boolean)`](routine-catalogue-invalidate-e61877c9b3.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md)
- Reads (inferred) · [`table:cards.contact_entries`](table-cards-contact-entries.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md)
- Writes (inferred) · [`table:access.contact_protection_scopes`](table-access-contact-protection-scopes.md), [`table:access.contact_protections`](table-access-contact-protections.md)
