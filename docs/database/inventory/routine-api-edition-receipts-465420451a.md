# api.edition_receipts(uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

List complete receipts visible under current rights.

**routine** · planned · `007_preparation`

`(p_preparation uuid, p_delivery uuid DEFAULT NULL::uuid) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.edition_receipt(uuid)`](routine-preparation-edition-receipt-a73fba3751.md), [`routine:sources.available(uuid)`](routine-sources-available-93ca378010.md)
- Reads (inferred) · [`table:preparation.edition_members`](table-preparation-edition-members.md), [`table:preparation.editions`](table-preparation-editions.md)
