# api.catalogue_facets(jsonb,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/readers.md) · [Index](inventory-api.md)

Count distinct matching services for each effective fact, term, language and delivery mode.

**routine** · planned · `012_readers`

`(p_snapshot jsonb, p_filters jsonb DEFAULT '{}'::jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_map_reader EXECUTE

## Connections

- Calls (inferred) · [`routine:catalogue.assert_snapshot(jsonb,boolean)`](routine-catalogue-assert-snapshot-4f24dccb70.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md), [`routine:catalogue.taxonomy(jsonb,uuid)`](routine-catalogue-taxonomy-e81e7a8d28.md)
- Reads (inferred) · [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:cards.service_revisions`](table-cards-service-revisions.md)
