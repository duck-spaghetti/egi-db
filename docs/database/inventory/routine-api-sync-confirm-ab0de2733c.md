# api.sync_confirm(uuid,uuid,text[])

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Confirm a live comparison once, recording individual input errors without discarding valid rows.

**routine** · planned · `007_preparation`

`(p_preparation uuid, p_token uuid, p_keys text[] DEFAULT NULL::text[]) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md), [`routine:preparation.require_acquisition(uuid,uuid,boolean)`](routine-preparation-require-acquisition-8f0b7afef8.md), [`routine:preparation.sync_result(uuid)`](routine-preparation-sync-result-5f8948742d.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
- Mentions (inferred) · [`table:preparation.sync_plans`](table-preparation-sync-plans.md), [`table:preparation.sync_versions`](table-preparation-sync-versions.md)
- Reads (inferred) · [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.sync_plans`](table-preparation-sync-plans.md), [`table:preparation.sync_versions`](table-preparation-sync-versions.md)
- Writes (inferred) · [`table:preparation.sync_entries`](table-preparation-sync-entries.md), [`table:preparation.sync_versions`](table-preparation-sync-versions.md)
