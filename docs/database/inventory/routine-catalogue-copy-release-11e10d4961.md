# catalogue.copy_release(catalogue.releases)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Copy an earlier frozen dependency set into a newly reviewed restore candidate.

**routine** · internal · `011_publication`

`(r catalogue.releases) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:catalogue.release_aliases`](table-catalogue-release-aliases.md), [`table:catalogue.release_coverage`](table-catalogue-release-coverage.md), [`table:catalogue.release_dependencies`](table-catalogue-release-dependencies.md), [`table:catalogue.release_entries`](table-catalogue-release-entries.md), [`table:catalogue.release_inputs`](table-catalogue-release-inputs.md), [`table:catalogue.release_positions`](table-catalogue-release-positions.md), [`table:catalogue.release_translations`](table-catalogue-release-translations.md)
- Target of calls (inferred) · [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md)
- Writes (inferred) · [`table:catalogue.release_aliases`](table-catalogue-release-aliases.md), [`table:catalogue.release_coverage`](table-catalogue-release-coverage.md), [`table:catalogue.release_dependencies`](table-catalogue-release-dependencies.md), [`table:catalogue.release_entries`](table-catalogue-release-entries.md), [`table:catalogue.release_inputs`](table-catalogue-release-inputs.md), [`table:catalogue.release_positions`](table-catalogue-release-positions.md), [`table:catalogue.release_translations`](table-catalogue-release-translations.md)
