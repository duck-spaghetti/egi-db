# api.visibility_set(uuid,text,uuid,boolean,bigint,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/publication.md) · [Index](inventory-api.md)

Apply or lift a current restriction on a listing, location, address or point.

**routine** · planned · `011_publication`

`(p_catalogue uuid, p_kind text, p_target uuid, p_hidden boolean, p_expected bigint, p_reason text) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.invalidate(uuid,boolean)`](routine-catalogue-invalidate-e61877c9b3.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md)
- Reads (inferred) · [`table:cards.addresses`](table-cards-addresses.md), [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.release_dependencies`](table-catalogue-release-dependencies.md), [`table:catalogue.releases`](table-catalogue-releases.md), [`view:catalogue.shared_entities`](view-catalogue-shared-entities.md)
- Writes (inferred) · [`table:access.visibility_policies`](table-access-visibility-policies.md)
