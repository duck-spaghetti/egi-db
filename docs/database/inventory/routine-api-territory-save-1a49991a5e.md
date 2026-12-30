# api.territory_save(text,uuid,text,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Save a named territory and optional boundary against its expected revision.

**routine** · planned · `005_references`

`(p_code text, p_expected uuid, p_name text, p_boundary jsonb DEFAULT NULL::jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:access.open_scope(text,uuid,uuid,text[])`](routine-access-open-scope-42e4d85b5a.md), [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md)
- Mentions (inferred) · [`table:geo.territories`](table-geo-territories.md)
- Reads (inferred) · [`table:geo.territories`](table-geo-territories.md)
- Writes (inferred) · [`table:geo.territories`](table-geo-territories.md), [`table:geo.territory_revisions`](table-geo-territory-revisions.md)
