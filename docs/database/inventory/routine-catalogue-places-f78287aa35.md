# catalogue.places(jsonb,uuid,uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/readers.md) · [Index](inventory-catalogue.md)

Assemble visible sites, scoped facts, overrides and references for a service.

**routine** · internal · `012_readers`

`(ctx jsonb, lid uuid, rev uuid, detail boolean) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.hidden(uuid,text,uuid)`](routine-access-hidden-c06bf960ff.md), [`routine:cards.opening(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-opening-dba15b86b5.md), [`routine:catalogue.addresses(jsonb,uuid,uuid,uuid,uuid)`](routine-catalogue-addresses-c8fdcaf661.md), [`routine:catalogue.contacts(jsonb,uuid,uuid,uuid,boolean)`](routine-catalogue-contacts-1bd7eba4db.md), [`routine:catalogue.details(jsonb,uuid,uuid,uuid,jsonb)`](routine-catalogue-details-340c92487f.md), [`routine:catalogue.label(jsonb,uuid,text)`](routine-catalogue-label-4dfc391226.md), [`routine:catalogue.organizations(jsonb,uuid)`](routine-catalogue-organizations-98c68d567b.md)
- Reads (inferred) · [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.location_revisions`](table-cards-location-revisions.md), [`table:cards.service_at_location`](table-cards-service-at-location.md)
- Target of calls (inferred) · [`routine:catalogue.present(jsonb,uuid,uuid,uuid,uuid,uuid[],text)`](routine-catalogue-present-1058ad23a2.md)
