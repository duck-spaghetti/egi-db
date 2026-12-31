# catalogue.report_log(catalogue.reports,uuid,uuid,text,text,jsonb)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Record a review action and advance the receipt revision in one transaction.

**routine** · internal · `010_moderation`

`(r catalogue.reports, eid uuid, who uuid, op text, note text, payload jsonb) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md)
- Target of calls (inferred) · [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_relocate(uuid,uuid,bigint,double precision,double precision,text)`](routine-api-report-relocate-41820fbe0e.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:catalogue.settle_comparison()`](routine-catalogue-settle-comparison-ed6f224118.md)
- Writes (inferred) · [`table:catalogue.decisions`](table-catalogue-decisions.md), [`table:catalogue.reports`](table-catalogue-reports.md)
