# api.evidence_step(uuid,text,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Record extraction start or an authorized safe failure.

**routine** · planned · `004_sources`

`(p_operation uuid, p_state text, p_code text DEFAULT NULL::text) → text`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:sources.own_intent(uuid,boolean)`](routine-sources-own-intent-45dea2b64b.md)
- Mentions (inferred) · [`table:sources.intents`](table-sources-intents.md)
- Writes (inferred) · [`table:sources.intents`](table-sources-intents.md)
