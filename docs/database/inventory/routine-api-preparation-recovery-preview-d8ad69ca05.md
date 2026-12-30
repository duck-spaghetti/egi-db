# api.preparation_recovery_preview(uuid,uuid,uuid,text[])

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Compare selected historical fields on the same item before restoration.

**routine** · planned · `007_preparation`

`(p_preparation uuid, p_current uuid, p_origin uuid, p_fields text[]) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.body(uuid)`](routine-preparation-body-06dcf5dcb1.md)
- Reads (inferred) · [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md)
- Writes (inferred) · [`table:preparation.recovery_previews`](table-preparation-recovery-previews.md)
