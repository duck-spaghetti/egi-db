# api.contributions(uuid,uuid,uuid,integer,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/readers.md) · [Index](inventory-api.md)

Resolve exact adopted preparation members and visible assignments in a named release.

**routine** · planned · `012_readers`

`(p_catalogue uuid, p_preparation uuid, p_release uuid, p_limit integer DEFAULT 100, p_offset integer DEFAULT 0) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.input_access(uuid,uuid,boolean)`](routine-catalogue-input-access-921899d9c9.md), [`routine:catalogue.visible(uuid,uuid)`](routine-catalogue-visible-b68977b35b.md)
- Reads (inferred) · [`table:catalogue.adoption_members`](table-catalogue-adoption-members.md), [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.release_entries`](table-catalogue-release-entries.md), [`table:catalogue.release_inputs`](table-catalogue-release-inputs.md), [`table:catalogue.releases`](table-catalogue-releases.md), [`table:catalogue.support`](table-catalogue-support.md), [`table:preparation.items`](table-preparation-items.md)
