# hsds.project(jsonb,text,uuid,uuid,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/hsds.md) · [Contract](../../contracts/readers.md) · [Index](inventory-hsds.md)

Convert selected graph rows into the supported read-only HSDS representation.

**routine** · installed, consumer migration planned · `012_readers`

`(ctx jsonb, k text, item uuid, rev uuid, parent uuid, child uuid) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:catalogue.contacts(jsonb,uuid,uuid,uuid,boolean)`](routine-catalogue-contacts-1bd7eba4db.md), [`routine:catalogue.wording(jsonb,uuid)`](routine-catalogue-wording-2f9b14112b.md), [`routine:hsds.related_id(uuid,uuid)`](routine-hsds-related-id-180a9b6e28.md)
- Reads (inferred) · [`table:cards.addresses`](table-cards-addresses.md), [`table:cards.location_revisions`](table-cards-location-revisions.md), [`table:cards.organization_revisions`](table-cards-organization-revisions.md), [`table:cards.service_revisions`](table-cards-service-revisions.md)
- Target of calls (inferred) · [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md)
