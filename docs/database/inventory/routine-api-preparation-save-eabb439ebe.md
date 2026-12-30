# api.preparation_save(uuid,uuid,jsonb,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Save an atomic batch of selected typed or partial items against exact heads.

**routine** · planned · `007_preparation`

`(p_preparation uuid, p_request uuid, p_rows jsonb, p_reason text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md), [`routine:preparation.remember(uuid,uuid,uuid,text,jsonb,jsonb)`](routine-preparation-remember-174abfce36.md), [`routine:preparation.replayed(uuid,uuid,uuid,text,jsonb)`](routine-preparation-replayed-bbf173ab35.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
- Reads (inferred) · [`table:preparation.preparations`](table-preparation-preparations.md)
