# preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Apply a version-checked private item change while retaining its provenance and predecessor.

**routine** · internal · `007_preparation` → `018_editorial_safeguards`

`(pid uuid, who uuid, entry jsonb, note text, method text, source uuid DEFAULT NULL::uuid, recovery uuid DEFAULT NULL::uuid, recovered_fields text[] DEFAULT '{}'::text[]) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:cards.decide(uuid,uuid,uuid,text,jsonb,uuid[],uuid,text[])`](routine-cards-decide-fdfd12113e.md), [`routine:cards.eligible(uuid)`](routine-cards-eligible-3fa6831200.md), [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md), [`routine:preparation.require_acquisition(uuid,uuid,boolean)`](routine-preparation-require-acquisition-8f0b7afef8.md)
- Mentions (inferred) · [`table:preparation.items`](table-preparation-items.md)
- Reads (inferred) · [`table:preparation.acquisition_records`](table-preparation-acquisition-records.md), [`table:preparation.interpretations`](table-preparation-interpretations.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.normalized_subjects`](table-preparation-normalized-subjects.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.proposals`](table-preparation-proposals.md), [`view:catalogue.prepared_reports`](view-catalogue-prepared-reports.md)
- Target of calls (inferred) · [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.preparation_recover(uuid,uuid,text)`](routine-api-preparation-recover-725feefce0.md), [`routine:api.preparation_save(uuid,uuid,jsonb,text)`](routine-api-preparation-save-eabb439ebe.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md)
- Writes (inferred) · [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.proposals`](table-preparation-proposals.md)
