# api.report_relocate(uuid,uuid,bigint,double precision,double precision,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Recompute every destination while retaining the original assignment history.

**routine** · planned · `010_moderation`

`(p_scope uuid, p_report uuid, p_expected bigint, p_lon double precision, p_lat double precision, p_reason text) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:catalogue.report_access(uuid,uuid,boolean)`](routine-catalogue-report-access-1abb09a723.md), [`routine:catalogue.report_log(catalogue.reports,uuid,uuid,text,text,jsonb)`](routine-catalogue-report-log-6e2a8e7c6e.md), [`routine:catalogue.route(catalogue.reports)`](routine-catalogue-route-dbf2a1f2be.md), [`routine:geo.point(double precision,double precision)`](routine-geo-point-6920b1f57e.md)
- Mentions (inferred) · [`table:catalogue.reports`](table-catalogue-reports.md)
- Writes (inferred) · [`table:catalogue.reports`](table-catalogue-reports.md)
