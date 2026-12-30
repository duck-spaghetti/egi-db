# api.verify_listing(uuid,uuid,uuid,text,text,text,timestamp with time zone)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Attach a dated verification fact to the expected working listing version.

**routine** · planned · `010_moderation`

`(p_catalogue uuid, p_listing uuid, p_version uuid, p_status text, p_method text, p_reason text, p_until timestamp with time zone DEFAULT NULL::timestamp with time zone) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md)
- Reads (inferred) · [`table:catalogue.listings`](table-catalogue-listings.md)
- Writes (inferred) · [`table:catalogue.verifications`](table-catalogue-verifications.md)
