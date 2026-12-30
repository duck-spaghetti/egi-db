# access.digest(jsonb)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Compute the receipt digest of normalized JSONB. It is not a bearer credential.

**routine** · internal · `001_platform`

`(body jsonb) → text`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md), [`routine:ai.leased(uuid,uuid,uuid)`](routine-ai-leased-5630f764a2.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.ai_claim(uuid)`](routine-api-ai-claim-52bf9f3055.md), [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_snapshot(uuid,text,uuid,uuid,uuid,text,timestamp with time zone,uuid)`](routine-api-catalogue-snapshot-7483e7b875.md), [`routine:api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)`](routine-api-position-request-5705967ce8.md), [`routine:api.registry_ack(uuid,text)`](routine-api-registry-ack-103b5dc71f.md), [`routine:api.registry_export()`](routine-api-registry-export-b79c4ec05d.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_disposed(uuid,jsonb)`](routine-api-visitor-disposed-063f1e6c00.md), [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md), [`routine:api.visitor_status(text)`](routine-api-visitor-status-6c6c65a71e.md), [`routine:api.visitor_submit(uuid,uuid,text,jsonb,uuid[])`](routine-api-visitor-submit-a0c2b3dcac.md), [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md), [`routine:catalogue.compare(uuid,jsonb)`](routine-catalogue-compare-01ee8a08ae.md), [`routine:catalogue.signal_candidate()`](routine-catalogue-signal-candidate-13e8db23bc.md), [`routine:catalogue.signal_change()`](routine-catalogue-signal-change-ebcaff1d78.md), [`routine:catalogue.signal_gap()`](routine-catalogue-signal-gap-af1d18cdfd.md), [`routine:hsds.related_id(uuid,uuid)`](routine-hsds-related-id-180a9b6e28.md), [`routine:i18n.unit(uuid,text,text,text)`](routine-i18n-unit-a9682aeeed.md), [`routine:preparation.remember(uuid,uuid,uuid,text,jsonb,jsonb)`](routine-preparation-remember-174abfce36.md), [`routine:preparation.replayed(uuid,uuid,uuid,text,jsonb)`](routine-preparation-replayed-bbf173ab35.md)
