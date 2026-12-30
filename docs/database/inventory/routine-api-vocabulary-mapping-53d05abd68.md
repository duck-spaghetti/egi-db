# api.vocabulary_mapping(uuid,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Resolve authorized source labels using a versioned mapping.

**routine** · planned · `005_references`

`(p_release uuid, p_axis uuid, p_source uuid) → TABLE(source_label text, mapping_version text, term_id uuid)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE · egi_reference_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md)
- Reads (inferred) · [`table:taxonomy.source_mappings`](table-taxonomy-source-mappings.md)
