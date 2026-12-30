# api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/publication.md) · [Index](inventory-api.md)

Freeze all inputs under a request key or copy an earlier activated release for fresh review.

**routine** · planned · `011_publication`

`(p_catalogue uuid, p_request uuid, p_revision bigint, p_expected uuid, p_reason text, p_restore uuid DEFAULT NULL::uuid) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:catalogue.assert_releasable(catalogue.releases,uuid)`](routine-catalogue-assert-releasable-52dbd4fb25.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.copy_release(catalogue.releases)`](routine-catalogue-copy-release-11e10d4961.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md)
- Mentions (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.releases`](table-catalogue-releases.md)
- Reads (inferred) · [`table:catalogue.activations`](table-catalogue-activations.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.releases`](table-catalogue-releases.md)
- Writes (inferred) · [`table:catalogue.releases`](table-catalogue-releases.md)
