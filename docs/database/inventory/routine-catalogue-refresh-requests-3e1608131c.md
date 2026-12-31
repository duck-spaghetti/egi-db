# catalogue.refresh_requests(uuid)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Rebuild outstanding translation targets from the catalogue’s selected revision closure.

**routine** · internal · `009_catalogue`

`(cid uuid) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.taxonomy_adoptions`](table-catalogue-taxonomy-adoptions.md), [`table:i18n.revision_content_links`](table-i18n-revision-content-links.md), [`table:taxonomy.term_revisions`](table-taxonomy-term-revisions.md), [`view:catalogue.shared_entities`](view-catalogue-shared-entities.md)
- Target of calls (inferred) · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.catalogue_settings(uuid,bigint,text[],jsonb,uuid[],text)`](routine-api-catalogue-settings-717dbf8f9b.md), [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md), [`routine:api.withdraw_listing(uuid,uuid,uuid,text)`](routine-api-withdraw-listing-a4955ce5e8.md)
- Writes (inferred) · [`table:i18n.translation_update_requests`](table-i18n-translation-update-requests.md)
