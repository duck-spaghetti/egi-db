# api.evidence_read(uuid,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Resolve authorized private storage for the original or an exact extraction.

**routine** · planned · `004_sources`

`(p_source uuid, p_acquisition uuid, p_extraction uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_evidence_writer EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:sources.assert_evidence(uuid,uuid,boolean)`](routine-sources-assert-evidence-51b3cf9477.md), [`routine:sources.describe_object(uuid,uuid)`](routine-sources-describe-object-f4d5269cad.md)
