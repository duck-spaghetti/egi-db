# sources.own_intent(uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

Require the appropriate actor and lifecycle for an existing storage request.

**routine** · internal · `004_sources`

`(op uuid, writing boolean) → sources.intents`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:sources.assert_evidence(uuid,uuid,boolean)`](routine-sources-assert-evidence-51b3cf9477.md)
- Mentions (inferred) · [`table:sources.intents`](table-sources-intents.md)
- Reads (inferred) · [`table:sources.intents`](table-sources-intents.md)
- Target of calls (inferred) · [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md), [`routine:api.evidence_status(uuid)`](routine-api-evidence-status-8c757aebaa.md), [`routine:api.evidence_step(uuid,text,text)`](routine-api-evidence-step-5745a48a07.md)
