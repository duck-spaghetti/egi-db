# api.vocabulary_axes(uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

List exact release and axis identifiers.

**routine** · planned · `005_references`

`(p_release uuid DEFAULT NULL::uuid) → TABLE(release_id uuid, vocabulary text, version text, axis_id uuid, axis_code text, label text)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE · egi_reference_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md)
- Reads (inferred) · [`table:taxonomy.axes`](table-taxonomy-axes.md), [`table:taxonomy.release_axes`](table-taxonomy-release-axes.md), [`table:taxonomy.releases`](table-taxonomy-releases.md), [`table:taxonomy.vocabularies`](table-taxonomy-vocabularies.md)
