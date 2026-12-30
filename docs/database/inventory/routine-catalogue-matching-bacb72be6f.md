# catalogue.matching(jsonb,uuid,uuid,uuid,jsonb)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/readers.md) · [Index](inventory-catalogue.md)

Find bindings that satisfy all requested site filters together, retaining eligible remote services.

**routine** · internal · `012_readers`

`(ctx jsonb, lid uuid, lv uuid, rev uuid, f jsonb) → uuid[]`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.hidden(uuid,text,uuid)`](routine-access-hidden-c06bf960ff.md), [`routine:cards.open_state(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-open-state-54df405ddd.md), [`routine:catalogue.area_allowed(jsonb,uuid,uuid,uuid)`](routine-catalogue-area-allowed-1a78a5af1e.md), [`routine:catalogue.same_site(jsonb,jsonb,jsonb)`](routine-catalogue-same-site-21cdfb43db.md), [`routine:catalogue.taxonomy(jsonb,uuid)`](routine-catalogue-taxonomy-e81e7a8d28.md)
- Reads (inferred) · [`table:cards.addresses`](table-cards-addresses.md), [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:cards.service_languages`](table-cards-service-languages.md), [`table:cards.service_revisions`](table-cards-service-revisions.md)
- Target of calls (inferred) · [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md)
