# api.report_detail(uuid,uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Read a receipt, entries and decisions. Submitter data requires separate authority.

**routine** · planned · `010_moderation`

`(p_scope uuid, p_report uuid, p_contact boolean DEFAULT false) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:catalogue.report_access(uuid,uuid,boolean)`](routine-catalogue-report-access-1abb09a723.md)
- Mentions (inferred) · [`table:catalogue.reports`](table-catalogue-reports.md)
- Reads (inferred) · [`table:catalogue.assignments`](table-catalogue-assignments.md), [`table:catalogue.decisions`](table-catalogue-decisions.md), [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.submissions`](table-catalogue-submissions.md)
