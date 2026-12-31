# sources.visitor_writer(uuid)

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-sources.md)

Require the current writer’s source edit and evidence grants.

**routine** · internal · `016_visitor_contributions`

`(cid uuid) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md)
- Reads (inferred) · [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md)
- Target of calls (inferred) · [`routine:api.visitor_disposed(uuid,jsonb)`](routine-api-visitor-disposed-063f1e6c00.md), [`routine:api.visitor_upload_begin(uuid,uuid,integer,jsonb)`](routine-api-visitor-upload-begin-273929b69d.md), [`routine:api.visitor_upload_finish(uuid,jsonb,text)`](routine-api-visitor-upload-finish-f003dd94d0.md)
