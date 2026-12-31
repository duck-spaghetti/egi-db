# catalogue.route(catalogue.reports)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Assign one report to all covering territories or to the general inbox when none match.

**routine** · internal · `010_moderation`

`(r catalogue.reports) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.territories`](table-catalogue-territories.md), [`table:geo.territory_revisions`](table-geo-territory-revisions.md)
- Target of calls (inferred) · [`routine:api.report_relocate(uuid,uuid,bigint,double precision,double precision,text)`](routine-api-report-relocate-41820fbe0e.md), [`routine:catalogue.route_new()`](routine-catalogue-route-new-ef7ea5434f.md)
- Writes (inferred) · [`table:catalogue.assignments`](table-catalogue-assignments.md)
