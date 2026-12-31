# catalogue.assert_releasable(catalogue.releases,uuid)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Validate authorization, approval inputs and dependencies before selecting a candidate for public use.

**routine** · internal · `011_publication` → `018_editorial_safeguards`

`(r catalogue.releases, who uuid) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:catalogue.check_selection(catalogue.releases,uuid)`](routine-catalogue-check-selection-3214e4f231.md), [`routine:catalogue.release_origins(uuid)`](routine-catalogue-release-origins-78af6e0918.md)
- Reads (inferred) · [`table:access.source_admissions`](table-access-source-admissions.md), [`table:sources.registry`](table-sources-registry.md)
- Target of calls (inferred) · [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md)
