# catalogue.settle_comparison()

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Close corresponding comparison work when an adoption reaches its decision.

**routine** · internal · `010_moderation`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:catalogue.report_log(catalogue.reports,uuid,uuid,text,text,jsonb)`](routine-catalogue-report-log-6e2a8e7c6e.md)
- Mentions (inferred) · [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.reports`](table-catalogue-reports.md)
- Reads (inferred) · [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.match_candidates`](table-catalogue-match-candidates.md), [`table:catalogue.reports`](table-catalogue-reports.md)
- Target of invokes (catalogue) · [`trigger:catalogue.adoptions.settle_adoption`](table-catalogue-adoptions.md)
- Writes (inferred) · [`table:catalogue.entries`](table-catalogue-entries.md)
