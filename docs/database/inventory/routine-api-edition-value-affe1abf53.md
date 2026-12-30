# api.edition_value(uuid,uuid,text,text,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Resolve a typed JSON or CSV selector against the exact captured record.

**routine** · planned · `007_preparation`

`(p_preparation uuid, p_edition uuid, p_member text, p_record text, p_path jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.require_acquisition(uuid,uuid,boolean)`](routine-preparation-require-acquisition-8f0b7afef8.md), [`routine:preparation.resolve_path(jsonb,jsonb)`](routine-preparation-resolve-path-203758d9d6.md)
- Reads (inferred) · [`table:preparation.acquisition_records`](table-preparation-acquisition-records.md), [`table:preparation.edition_members`](table-preparation-edition-members.md), [`table:preparation.locators`](table-preparation-locators.md), [`table:preparation.record_versions`](table-preparation-record-versions.md), [`table:preparation.records`](table-preparation-records.md)
