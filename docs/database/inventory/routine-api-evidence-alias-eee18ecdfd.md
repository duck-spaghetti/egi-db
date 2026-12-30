# api.evidence_alias(uuid,text,text,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Resolve a historical reference or pin it exactly once.

**routine** · planned · `004_sources`

`(p_source uuid, p_archive text, p_key text, p_acquisition uuid DEFAULT NULL::uuid, p_extraction uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:sources.assert_evidence(uuid,uuid,boolean)`](routine-sources-assert-evidence-51b3cf9477.md)
- Mentions (inferred) · [`table:sources.cm_aliases`](table-sources-cm-aliases.md)
- Reads (inferred) · [`table:sources.cm_aliases`](table-sources-cm-aliases.md)
- Writes (inferred) · [`table:sources.cm_aliases`](table-sources-cm-aliases.md)
