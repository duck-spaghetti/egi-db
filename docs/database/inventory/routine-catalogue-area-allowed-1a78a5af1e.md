# catalogue.area_allowed(jsonb,uuid,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/readers.md) · [Index](inventory-catalogue.md)

Test territorial selection against the proper current or frozen service decision.

**routine** · internal · `012_readers`

`(ctx jsonb, lid uuid, lv uuid, rev uuid) → boolean`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:cards.revision_territories`](table-cards-revision-territories.md), [`table:catalogue.release_coverage`](table-catalogue-release-coverage.md), [`table:catalogue.territories`](table-catalogue-territories.md), [`table:geo.service_coverage`](table-geo-service-coverage.md)
- Target of calls (inferred) · [`routine:catalogue.matching(jsonb,uuid,uuid,uuid,jsonb)`](routine-catalogue-matching-bacb72be6f.md)
