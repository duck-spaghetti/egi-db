# sources.assert_evidence(uuid,uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

Require current source authority for the requested acquisition and operation.

**routine** · internal · `004_sources`

`(origin uuid, acquisition uuid, writing boolean) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:sources.available(uuid)`](routine-sources-available-93ca378010.md)
- Reads (inferred) · [`table:sources.acquisitions`](table-sources-acquisitions.md)
- Target of calls (inferred) · [`routine:api.evidence_alias(uuid,text,text,uuid,uuid)`](routine-api-evidence-alias-eee18ecdfd.md), [`routine:api.evidence_begin(uuid,uuid,jsonb)`](routine-api-evidence-begin-d9f7f7e471.md), [`routine:api.evidence_read(uuid,uuid,uuid)`](routine-api-evidence-read-c0a4223164.md), [`routine:api.evidence_use(uuid,uuid,text,text,boolean)`](routine-api-evidence-use-91f65bcf9e.md), [`routine:api.preparation_link(uuid,uuid,bigint,uuid)`](routine-api-preparation-link-af6eb61a1a.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:preparation.require_acquisition(uuid,uuid,boolean)`](routine-preparation-require-acquisition-8f0b7afef8.md), [`routine:sources.own_intent(uuid,boolean)`](routine-sources-own-intent-45dea2b64b.md)
