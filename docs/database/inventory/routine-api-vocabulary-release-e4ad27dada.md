# api.vocabulary_release(text,text,jsonb,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Install a complete vocabulary version or fork one earlier release.

**routine** · planned · `005_references`

`(p_code text, p_version text, p_body jsonb, p_base uuid DEFAULT NULL::uuid) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_reference_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md)
- Mentions (inferred) · [`table:taxonomy.releases`](table-taxonomy-releases.md)
- Reads (inferred) · [`table:taxonomy.axes`](table-taxonomy-axes.md), [`table:taxonomy.broader_links`](table-taxonomy-broader-links.md), [`table:taxonomy.releases`](table-taxonomy-releases.md), [`table:taxonomy.terms`](table-taxonomy-terms.md), [`table:taxonomy.vocabularies`](table-taxonomy-vocabularies.md)
- Writes (inferred) · [`table:taxonomy.axes`](table-taxonomy-axes.md), [`table:taxonomy.broader_links`](table-taxonomy-broader-links.md), [`table:taxonomy.release_axes`](table-taxonomy-release-axes.md), [`table:taxonomy.releases`](table-taxonomy-releases.md), [`table:taxonomy.source_mappings`](table-taxonomy-source-mappings.md), [`table:taxonomy.term_revisions`](table-taxonomy-term-revisions.md), [`table:taxonomy.terms`](table-taxonomy-terms.md), [`table:taxonomy.vocabularies`](table-taxonomy-vocabularies.md)
