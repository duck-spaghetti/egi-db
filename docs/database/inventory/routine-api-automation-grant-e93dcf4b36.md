# api.automation_grant(uuid,uuid,uuid,uuid,text,boolean,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-api.md)

Version a source, actor, operation and area authorization for clean changes.

**routine** · planned · `009_catalogue`

`(p_catalogue uuid, p_source uuid, p_actor uuid, p_area uuid, p_operation text, p_enabled boolean, p_reason text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md)
- Reads (inferred) · [`table:access.actors`](table-access-actors.md), [`table:access.automation_policies`](table-access-automation-policies.md), [`table:access.source_admissions`](table-access-source-admissions.md)
- Writes (inferred) · [`table:access.automation_policies`](table-access-automation-policies.md)
