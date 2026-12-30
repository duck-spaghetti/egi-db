# api.catalogue_history(uuid,bigint,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-api.md)

Page attributed working events by descending event key.

**routine** · planned · `009_catalogue`

`(p_catalogue uuid, p_before bigint DEFAULT NULL::bigint, p_limit integer DEFAULT 100) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md)
- Reads (inferred) · [`table:catalogue.events`](table-catalogue-events.md)
