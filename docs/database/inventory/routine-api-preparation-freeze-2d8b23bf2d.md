# api.preparation_freeze(uuid,uuid,bigint,text,uuid[])

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Pin the requested working versions, including non-service items.

**routine** · planned · `007_preparation`

`(p_preparation uuid, p_request uuid, p_expected bigint, p_reason text, p_pins uuid[] DEFAULT NULL::uuid[]) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.remember(uuid,uuid,uuid,text,jsonb,jsonb)`](routine-preparation-remember-174abfce36.md), [`routine:preparation.replayed(uuid,uuid,uuid,text,jsonb)`](routine-preparation-replayed-bbf173ab35.md)
- Reads (inferred) · [`table:preparation.preparations`](table-preparation-preparations.md)
