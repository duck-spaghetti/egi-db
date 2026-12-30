# access.actor(boolean,uuid,uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Internal operation under the domain owner

**routine** · internal · `002_access`

`(writing boolean DEFAULT false, resource uuid DEFAULT NULL::uuid, item uuid DEFAULT NULL::uuid, geographic boolean DEFAULT false) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.sessions`](table-access-sessions.md)
- Target of calls (inferred) · [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md), [`routine:api.address_lookup(text,text,uuid,boolean)`](routine-api-address-lookup-c45ea1bb1c.md), [`routine:api.address_status()`](routine-api-address-status-e224ac887a.md), [`routine:api.address_suggest(text,text,uuid,boolean,text)`](routine-api-address-suggest-5f46ee2f23.md), [`routine:api.ai_budget()`](routine-api-ai-budget-3e5a82f479.md), [`routine:api.calendar_publish(text,uuid,uuid,jsonb,text)`](routine-api-calendar-publish-38a6761d2d.md), [`routine:api.calendars(uuid)`](routine-api-calendars-7aed141711.md), [`routine:api.languages()`](routine-api-languages-dd0e72b378.md), [`routine:api.position_observe(uuid,uuid,uuid,double precision,double precision,text,text,numeric)`](routine-api-position-observe-8bedb523e8.md), [`routine:api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)`](routine-api-position-request-5705967ce8.md), [`routine:api.position_review(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-position-review-d346eb7c72.md), [`routine:api.preparation_create(uuid,text,timestamp with time zone)`](routine-api-preparation-create-27eac0beb1.md), [`routine:api.preparation_list(boolean)`](routine-api-preparation-list-2f7a8f788f.md), [`routine:api.register_language(text,text,text,text)`](routine-api-register-language-8b6d59dd8b.md), [`routine:api.registry_begin(uuid)`](routine-api-registry-begin-37178c14b0.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_relocate(uuid,uuid,bigint,double precision,double precision,text)`](routine-api-report-relocate-41820fbe0e.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.set_grants(text,uuid,uuid,text[])`](routine-api-set-grants-d36334733a.md), [`routine:api.source_list()`](routine-api-source-list-ae47ed6e9e.md), [`routine:api.source_register(uuid,jsonb)`](routine-api-source-register-03b4777eb6.md), [`routine:api.territories()`](routine-api-territories-e44a44b156.md), [`routine:api.territory_save(text,uuid,text,jsonb)`](routine-api-territory-save-1a49991a5e.md), [`routine:api.vocabulary_axes(uuid)`](routine-api-vocabulary-axes-1b69039e0e.md), [`routine:api.vocabulary_terms(uuid,uuid,text,date,integer,integer)`](routine-api-vocabulary-terms-7f1d98451b.md), [`routine:catalogue.record_withdrawal()`](routine-catalogue-record-withdrawal-2651de1870.md), [`routine:catalogue.settle_comparison()`](routine-catalogue-settle-comparison-ed6f224118.md)
