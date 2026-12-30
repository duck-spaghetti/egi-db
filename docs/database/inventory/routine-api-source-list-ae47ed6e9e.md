# api.source_list()

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

List visible sources and current admission decisions.

**routine** · planned · `004_sources`

`() → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_evidence_writer EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.source_admissions`](table-access-source-admissions.md), [`table:sources.registry`](table-sources-registry.md)
