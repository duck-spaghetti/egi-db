# api.preparation_history(uuid,uuid,integer,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Read attributed actions or the exact versions of one item.

**routine** · planned · `007_preparation`

`(p_preparation uuid, p_item uuid DEFAULT NULL::uuid, p_limit integer DEFAULT 100, p_offset integer DEFAULT 0) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.body(uuid)`](routine-preparation-body-06dcf5dcb1.md)
- Reads (inferred) · [`table:cards.value_decisions`](table-cards-value-decisions.md), [`table:preparation.history`](table-preparation-history.md), [`table:preparation.item_versions`](table-preparation-item-versions.md)
