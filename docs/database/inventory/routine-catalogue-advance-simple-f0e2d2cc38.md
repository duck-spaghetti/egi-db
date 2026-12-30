# catalogue.advance_simple(catalogue.adoptions,uuid,text)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Update eligible simple listings while preserving reviewed identity and withdrawal decisions.

**routine** · internal · `009_catalogue`

`(a catalogue.adoptions, who uuid, note text) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:cards.service_revisions`](table-cards-service-revisions.md), [`table:catalogue.adoption_members`](table-catalogue-adoption-members.md), [`table:catalogue.exclusions`](table-catalogue-exclusions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.offer_assignments`](table-catalogue-offer-assignments.md), [`table:catalogue.support`](table-catalogue-support.md), [`table:preparation.item_versions`](table-preparation-item-versions.md)
- Target of calls (inferred) · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md)
- Writes (inferred) · [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.offer_assignments`](table-catalogue-offer-assignments.md), [`table:catalogue.support`](table-catalogue-support.md)
