# catalogue.authorize(uuid,text,boolean,uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Internal operation under the domain owner

**routine** · internal · `009_catalogue`

`(cid uuid, cap text, writing boolean DEFAULT true, item uuid DEFAULT NULL::uuid, geographic boolean DEFAULT false) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md)
- Reads (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md)
- Target of calls (inferred) · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_preview(uuid,uuid,integer,integer)`](routine-api-adoption-preview-504089cf2f.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid)`](routine-api-adoption-resolve-5ddf10c61d.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.automation_grant(uuid,uuid,uuid,uuid,text,boolean,text)`](routine-api-automation-grant-e93dcf4b36.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.catalogue_history(uuid,bigint,integer)`](routine-api-catalogue-history-2a620576be.md), [`routine:api.catalogue_overview(uuid)`](routine-api-catalogue-overview-487dbca362.md), [`routine:api.catalogue_settings(uuid,bigint,text[],jsonb,uuid[],text)`](routine-api-catalogue-settings-717dbf8f9b.md), [`routine:api.intake_setting(uuid,boolean,text)`](routine-api-intake-setting-55225c5d63.md), [`routine:api.position_impacts(uuid,uuid)`](routine-api-position-impacts-962975381f.md), [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md), [`routine:api.report_inbox(uuid,boolean,uuid,boolean,integer,integer)`](routine-api-report-inbox-c2925d8379.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.service_area(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-service-area-dbe6e8dde1.md), [`routine:api.verify_listing(uuid,uuid,uuid,text,text,text,timestamp with time zone)`](routine-api-verify-listing-9228dd68a6.md), [`routine:api.withdraw_listing(uuid,uuid,uuid,text)`](routine-api-withdraw-listing-a4955ce5e8.md), [`routine:api.withdrawal_status(uuid,uuid,text[])`](routine-api-withdrawal-status-af1901b63f.md), [`routine:catalogue.report_access(uuid,uuid,boolean)`](routine-catalogue-report-access-1abb09a723.md), [`routine:geo.current_target(text,uuid,uuid,uuid,uuid,uuid,boolean)`](routine-geo-current-target-7f48b1b633.md)
