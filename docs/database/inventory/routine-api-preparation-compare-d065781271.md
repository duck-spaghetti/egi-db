# api.preparation_compare(uuid,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Compare two frozen selections by stable item identity.

**routine** · planned · `007_preparation`

`(p_preparation uuid, p_old uuid, p_new uuid) → TABLE(item_id uuid, before_version uuid, after_version uuid, outcome text)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.check_pin(uuid,uuid)`](routine-preparation-check-pin-71dde4bebc.md)
- Reads (inferred) · [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.members`](table-preparation-members.md)
