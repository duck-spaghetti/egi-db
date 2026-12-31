# hsds.graph(jsonb)

[Home](../../README.md) · [Domain](../../domains/hsds.md) · [Contract](../../contracts/readers.md) · [Index](inventory-hsds.md)

Build the authorized, reference-closed exchange graph and identify excluded records.

**routine** · installed, consumer migration planned · `012_readers`

`(ctx jsonb) → TABLE(kind text, id uuid, rev uuid, parent uuid, child uuid, reason text)`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.hidden(uuid,text,uuid)`](routine-access-hidden-c06bf960ff.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md), [`routine:hsds.related_id(uuid,uuid)`](routine-hsds-related-id-180a9b6e28.md)
- Reads (inferred) · [`table:cards.addresses`](table-cards-addresses.md), [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.location_revisions`](table-cards-location-revisions.md), [`table:cards.organization_links`](table-cards-organization-links.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:cards.service_revisions`](table-cards-service-revisions.md), [`table:catalogue.adoption_members`](table-catalogue-adoption-members.md), [`table:catalogue.release_inputs`](table-catalogue-release-inputs.md), [`table:preparation.item_versions`](table-preparation-item-versions.md)
- Target of calls (inferred) · [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md)
