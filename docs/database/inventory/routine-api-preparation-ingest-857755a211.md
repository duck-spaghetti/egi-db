# api.preparation_ingest(uuid,uuid,uuid,uuid,uuid,bytea,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Verify transient bytes, passages and assertions before storing observations and proposals.

**routine** · planned · `007_preparation`

`(p_preparation uuid, p_request uuid, p_run uuid, p_acquisition uuid, p_extraction uuid, p_bytes bytea, p_records jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:cards.elements(jsonb,integer)`](routine-cards-elements-7875d88ecd.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md), [`routine:preparation.observe(uuid,uuid,uuid,uuid,uuid,uuid,integer,jsonb,bytea,text,text,jsonb,text)`](routine-preparation-observe-0c0f22df42.md), [`routine:preparation.remember(uuid,uuid,uuid,text,jsonb,jsonb)`](routine-preparation-remember-174abfce36.md), [`routine:preparation.replayed(uuid,uuid,uuid,text,jsonb)`](routine-preparation-replayed-bbf173ab35.md), [`routine:preparation.require_acquisition(uuid,uuid,boolean)`](routine-preparation-require-acquisition-8f0b7afef8.md), [`routine:sources.describe_object(uuid,uuid)`](routine-sources-describe-object-f4d5269cad.md)
- Reads (inferred) · [`table:preparation.edition_members`](table-preparation-edition-members.md), [`table:preparation.processing_runs`](table-preparation-processing-runs.md)
