# api.vocabulary_terms(uuid,uuid,text,date,integer,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Find effective concepts and their broader terms in a single release.

**routine** · planned · `005_references`

`(p_release uuid, p_axis uuid, p_search text DEFAULT ''::text, p_date date DEFAULT CURRENT_DATE, p_limit integer DEFAULT 50, p_offset integer DEFAULT 0) → TABLE(term_id uuid, code text, label text, definition text, broader uuid[], valid_from date, valid_to date)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE · egi_reference_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md)
- Reads (inferred) · [`table:taxonomy.broader_links`](table-taxonomy-broader-links.md), [`table:taxonomy.term_revisions`](table-taxonomy-term-revisions.md), [`table:taxonomy.terms`](table-taxonomy-terms.md)
