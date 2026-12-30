# catalogue.proposed(uuid)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Combine the staged selection with the unaffected inputs for this catalogue only.

**routine** · internal · `009_catalogue`

`(aid uuid) → TABLE(item_id uuid, item_version uuid, preparation_id uuid, revision_id uuid, listing_id uuid, active boolean, changed boolean, autonomous boolean, old_revision uuid)`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:cards.service_revisions`](table-cards-service-revisions.md), [`table:catalogue.adoption_members`](table-catalogue-adoption-members.md), [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.exclusions`](table-catalogue-exclusions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.support`](table-catalogue-support.md), [`table:preparation.item_versions`](table-preparation-item-versions.md)
- Target of calls (inferred) · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:catalogue.compare(uuid,jsonb)`](routine-catalogue-compare-01ee8a08ae.md), [`routine:catalogue.connected(uuid,uuid[],uuid[])`](routine-catalogue-connected-baabea3d5f.md)
