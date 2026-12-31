# geo.current_target(text,uuid,uuid,uuid,uuid,uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-geo.md)

Check a location, binding and address against the currently authorized scope and exact version.

**routine** · internal · `010_moderation`

`(domain text, scope uuid, target uuid, version uuid, binding uuid, addr uuid, writing boolean) → TABLE(location_revision uuid, binding_version uuid, address jsonb)`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md)
- Reads (inferred) · [`table:cards.addresses`](table-cards-addresses.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md)
- Target of calls (inferred) · [`routine:api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)`](routine-api-position-request-5705967ce8.md), [`routine:geo.require_job(uuid,uuid,uuid)`](routine-geo-require-job-7f53ea347b.md)
