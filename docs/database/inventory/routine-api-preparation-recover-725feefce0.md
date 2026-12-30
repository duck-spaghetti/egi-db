# api.preparation_recover(uuid,uuid,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Create one new private version from a still-current preview.

**routine** · planned · `007_preparation`

`(p_preparation uuid, p_preview uuid, p_reason text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.body(uuid)`](routine-preparation-body-06dcf5dcb1.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
- Mentions (inferred) · [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.recovery_previews`](table-preparation-recovery-previews.md)
- Reads (inferred) · [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.recovery_previews`](table-preparation-recovery-previews.md)
- Writes (inferred) · [`table:preparation.recovery_origins`](table-preparation-recovery-origins.md), [`table:preparation.recovery_previews`](table-preparation-recovery-previews.md)
