# catalogue.visitor_limits(uuid,text)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Serialize the catalogue intake checks and apply the rolling hourly quota.

**routine** · internal · `016_visitor_contributions`

`(cid uuid, kind text) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md)
- Reads (inferred) · [`table:access.actors`](table-access-actors.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.intake_settings`](table-catalogue-intake-settings.md), [`table:catalogue.reports`](table-catalogue-reports.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
- Target of calls (inferred) · [`routine:api.visitor_upload_begin(uuid,uuid,integer,jsonb)`](routine-api-visitor-upload-begin-273929b69d.md), [`routine:catalogue.check_visitor_report()`](routine-catalogue-check-visitor-report-aaf1d54d54.md)
