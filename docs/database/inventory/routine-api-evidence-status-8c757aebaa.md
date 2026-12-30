# api.evidence_status(uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Read the initiating actor’s intent, state, safe failure and receipt.

**routine** · planned · `004_sources`

`(p_operation uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:sources.own_intent(uuid,boolean)`](routine-sources-own-intent-45dea2b64b.md)
- Mentions (inferred) · [`table:sources.intents`](table-sources-intents.md)
