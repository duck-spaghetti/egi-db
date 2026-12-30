# catalogue.report_access(uuid,uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Require correct scope and rights for a specific private or catalogue report.

**routine** · internal · `010_moderation`

`(scope uuid, rid uuid, writing boolean) → catalogue.reports`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md)
- Mentions (inferred) · [`table:catalogue.reports`](table-catalogue-reports.md)
- Reads (inferred) · [`table:catalogue.reports`](table-catalogue-reports.md)
- Target of calls (inferred) · [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_relocate(uuid,uuid,bigint,double precision,double precision,text)`](routine-api-report-relocate-41820fbe0e.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_evidence(uuid,uuid)`](routine-api-visitor-evidence-b5805c9518.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md)
