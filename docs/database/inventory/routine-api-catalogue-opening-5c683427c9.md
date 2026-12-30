# api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/readers.md) · [Index](inventory-api.md)

Resolve approved weekly or exception-aware opening status at the snapshot instant.

**routine** · planned · `012_readers`

`(p_snapshot jsonb, p_listing uuid, p_binding uuid DEFAULT NULL::uuid, p_category text DEFAULT 'service'::text, p_contact uuid DEFAULT NULL::uuid, p_weekly boolean DEFAULT false) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_map_reader EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.hidden(uuid,text,uuid)`](routine-access-hidden-c06bf960ff.md), [`routine:cards.opening(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-opening-dba15b86b5.md), [`routine:catalogue.assert_snapshot(jsonb,boolean)`](routine-catalogue-assert-snapshot-4f24dccb70.md), [`routine:catalogue.contacts(jsonb,uuid,uuid,uuid,boolean)`](routine-catalogue-contacts-1bd7eba4db.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md)
- Reads (inferred) · [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:cards.service_revisions`](table-cards-service-revisions.md)
