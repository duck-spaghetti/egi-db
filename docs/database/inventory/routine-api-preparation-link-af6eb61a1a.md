# api.preparation_link(uuid,uuid,bigint,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Link a verified original under separate workspace and source evidence grants.

**routine** · planned · `007_preparation`

`(p_preparation uuid, p_acquisition uuid, p_expected bigint, p_request uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md), [`routine:preparation.remember(uuid,uuid,uuid,text,jsonb,jsonb)`](routine-preparation-remember-174abfce36.md), [`routine:preparation.replayed(uuid,uuid,uuid,text,jsonb)`](routine-preparation-replayed-bbf173ab35.md), [`routine:sources.assert_evidence(uuid,uuid,boolean)`](routine-sources-assert-evidence-51b3cf9477.md)
- Reads (inferred) · [`table:preparation.preparations`](table-preparation-preparations.md), [`table:sources.acquisitions`](table-sources-acquisitions.md)
- Writes (inferred) · [`table:preparation.acquisition_links`](table-preparation-acquisition-links.md), [`table:sources.uses`](table-sources-uses.md)
