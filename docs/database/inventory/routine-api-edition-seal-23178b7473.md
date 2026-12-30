# api.edition_seal(uuid,uuid,uuid,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Pin verified parsed members and counts into one idempotent delivery receipt.

**routine** · planned · `007_preparation`

`(p_preparation uuid, p_source uuid, p_delivery uuid, p_manifest jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:cards.elements(jsonb,integer)`](routine-cards-elements-7875d88ecd.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.edition_receipt(uuid)`](routine-preparation-edition-receipt-a73fba3751.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md), [`routine:preparation.require_acquisition(uuid,uuid,boolean)`](routine-preparation-require-acquisition-8f0b7afef8.md)
- Mentions (inferred) · [`table:preparation.editions`](table-preparation-editions.md)
- Reads (inferred) · [`table:preparation.acquisition_records`](table-preparation-acquisition-records.md), [`table:preparation.edition_members`](table-preparation-edition-members.md), [`table:preparation.editions`](table-preparation-editions.md), [`table:preparation.record_versions`](table-preparation-record-versions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.contents`](table-sources-contents.md)
- Writes (inferred) · [`table:preparation.edition_members`](table-preparation-edition-members.md), [`table:preparation.editions`](table-preparation-editions.md)
