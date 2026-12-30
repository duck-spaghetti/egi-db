# api.public_sequence(uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/publication.md) · [Index](inventory-api.md)

Read the current global cache generation or exact catalogue public state.

**routine** · planned · `011_publication`

`(p_catalogue uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_map_reader EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md)
- Mentions (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md)
- Reads (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.public_state`](table-catalogue-public-state.md)
