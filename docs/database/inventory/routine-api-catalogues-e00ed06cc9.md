# api.catalogues(boolean)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/readers.md) · [Index](inventory-api.md)

List visible catalogue choices and their exact territory options without inferring a default.

**routine** · planned · `012_readers`

`(p_public boolean DEFAULT true) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_map_reader EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md), [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md)
- Reads (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.intake_settings`](table-catalogue-intake-settings.md), [`table:catalogue.releases`](table-catalogue-releases.md), [`table:catalogue.territories`](table-catalogue-territories.md), [`table:geo.territories`](table-geo-territories.md), [`table:geo.territory_revisions`](table-geo-territory-revisions.md)
