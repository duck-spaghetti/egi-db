# api.catalogue_lineage(jsonb,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/readers.md) · [Index](inventory-api.md)

Inspect the current or historical authorized support and decision identities for one listing.

**routine** · planned · `012_readers`

`(p_snapshot jsonb, p_listing uuid, p_version uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:catalogue.assert_snapshot(jsonb,boolean)`](routine-catalogue-assert-snapshot-4f24dccb70.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md)
- Reads (inferred) · [`table:cards.value_decisions`](table-cards-value-decisions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.support`](table-catalogue-support.md)
