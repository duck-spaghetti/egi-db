# catalogue.present(jsonb,uuid,uuid,uuid,uuid,uuid[],text)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/readers.md) · [Index](inventory-catalogue.md)

Project a listing or trial item with the requested level of detail under current restrictions.

**routine** · internal · `012_readers`

`(ctx jsonb, lid uuid, lv uuid, rev uuid, check_id uuid, matched uuid[], form text) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:cards.open_state(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-open-state-54df405ddd.md), [`routine:cards.opening(uuid,uuid,timestamp with time zone,text,uuid,boolean)`](routine-cards-opening-dba15b86b5.md), [`routine:catalogue.attribution(jsonb,uuid)`](routine-catalogue-attribution-7deb47a5ae.md), [`routine:catalogue.contacts(jsonb,uuid,uuid,uuid,boolean)`](routine-catalogue-contacts-1bd7eba4db.md), [`routine:catalogue.details(jsonb,uuid,uuid,uuid,jsonb)`](routine-catalogue-details-340c92487f.md), [`routine:catalogue.organizations(jsonb,uuid)`](routine-catalogue-organizations-98c68d567b.md), [`routine:catalogue.places(jsonb,uuid,uuid,boolean)`](routine-catalogue-places-f78287aa35.md), [`routine:catalogue.taxonomy(jsonb,uuid)`](routine-catalogue-taxonomy-e81e7a8d28.md), [`routine:catalogue.wording(jsonb,uuid)`](routine-catalogue-wording-2f9b14112b.md)
- Mentions (inferred) · [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.service_revisions`](table-cards-service-revisions.md)
- Reads (inferred) · [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.service_revisions`](table-cards-service-revisions.md), [`table:catalogue.verifications`](table-catalogue-verifications.md)
- Target of calls (inferred) · [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md)
