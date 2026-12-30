# api.service_area(uuid,uuid,uuid,uuid,boolean,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Decide geographic eligibility for a listing independently from a physical position.

**routine** · planned · `010_moderation`

`(p_catalogue uuid, p_listing uuid, p_version uuid, p_territory uuid, p_eligible boolean, p_reason text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md)
- Reads (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.territories`](table-catalogue-territories.md)
- Writes (inferred) · [`table:geo.service_coverage`](table-geo-service-coverage.md)
