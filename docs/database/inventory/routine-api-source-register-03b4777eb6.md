# api.source_register(uuid,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Register descriptive metadata once per actor and request key, without admitting it.

**routine** · planned · `004_sources`

`(p_request uuid, p_metadata jsonb) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_evidence_writer EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:access.open_scope(text,uuid,uuid,text[])`](routine-access-open-scope-42e4d85b5a.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md)
- Mentions (inferred) · [`table:sources.registry`](table-sources-registry.md)
- Reads (inferred) · [`table:sources.registry`](table-sources-registry.md)
- Writes (inferred) · [`table:sources.registry`](table-sources-registry.md)
