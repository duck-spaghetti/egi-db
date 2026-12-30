# api.position_impacts(uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Identify every working use of a shared location in this catalogue.

**routine** · planned · `010_moderation`

`(p_catalogue uuid, p_location uuid) → TABLE(listing_id uuid, listing_version uuid, binding_id uuid, binding_version uuid)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md)
- Reads (inferred) · [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md)
