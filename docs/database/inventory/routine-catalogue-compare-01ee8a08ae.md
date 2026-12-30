# catalogue.compare(uuid,jsonb)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Identify unresolved duplicates inside the proposed selection, respecting earlier exact decisions.

**routine** · internal · `009_catalogue`

`(aid uuid, pairs jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:access.protection_phone_key(text)`](routine-access-protection-phone-key-f93e98ffae.md), [`routine:cards.elements(jsonb,integer)`](routine-cards-elements-7875d88ecd.md), [`routine:catalogue.pairable(uuid[])`](routine-catalogue-pairable-71eb9f47ad.md), [`routine:catalogue.proposed(uuid)`](routine-catalogue-proposed-039e4d4933.md), [`routine:geo.search_key(text)`](routine-geo-search-key-4c5eee6c7b.md)
- Reads (inferred) · [`table:cards.contact_entries`](table-cards-contact-entries.md), [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.match_candidates`](table-catalogue-match-candidates.md), [`table:catalogue.resolution_decisions`](table-catalogue-resolution-decisions.md), [`table:preparation.subject_links`](table-preparation-subject-links.md)
- Target of calls (inferred) · [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md)
- Writes (inferred) · [`table:catalogue.match_candidates`](table-catalogue-match-candidates.md)
