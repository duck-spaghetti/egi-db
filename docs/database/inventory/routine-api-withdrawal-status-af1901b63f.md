# api.withdrawal_status(uuid,uuid,text[])

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Resolve current assignments and moderation holds for permitted preparation keys.

**routine** · planned · `010_moderation`

`(p_catalogue uuid, p_preparation uuid, p_keys text[]) → TABLE(item_key text, withdrawal_id uuid, listing_id uuid, revision bigint)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.input_access(uuid,uuid,boolean)`](routine-catalogue-input-access-921899d9c9.md)
- Reads (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.exclusions`](table-catalogue-exclusions.md), [`table:catalogue.moderation_withdrawals`](table-catalogue-moderation-withdrawals.md), [`table:catalogue.offer_assignments`](table-catalogue-offer-assignments.md), [`table:preparation.items`](table-preparation-items.md)
