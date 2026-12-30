# api.source_admit(uuid,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Record the first authorized publication admission for this origin.

**routine** · planned · `004_sources`

`(p_source uuid, p_reason text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md)
- Reads (inferred) · [`table:access.source_admissions`](table-access-source-admissions.md), [`table:sources.registry`](table-sources-registry.md)
- Writes (inferred) · [`table:access.source_admissions`](table-access-source-admissions.md)
