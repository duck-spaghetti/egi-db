# api.catalogue_supplements(jsonb,uuid[])

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/readers.md) · [Index](inventory-api.md)

Read fresh provider and visible linked contact data for a bounded set.

**routine** · planned · `012_readers`

`(p_snapshot jsonb, p_ids uuid[]) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_map_reader EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:catalogue.assert_snapshot(jsonb,boolean)`](routine-catalogue-assert-snapshot-4f24dccb70.md), [`routine:catalogue.contacts(jsonb,uuid,uuid,uuid,boolean)`](routine-catalogue-contacts-1bd7eba4db.md), [`routine:catalogue.organizations(jsonb,uuid)`](routine-catalogue-organizations-98c68d567b.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md)
