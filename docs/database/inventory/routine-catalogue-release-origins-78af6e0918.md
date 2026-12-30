# catalogue.release_origins(uuid)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Registered sources supporting the frozen entities, item versions, observed fields and selected interpretations.

**routine** · internal · `011_publication` → `018_editorial_safeguards`

`(rid uuid) → TABLE(source_id uuid)`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:catalogue.release_evidence(uuid)`](routine-catalogue-release-evidence-56d6f82e66.md)
- Target of calls (inferred) · [`routine:catalogue.assert_releasable(catalogue.releases,uuid)`](routine-catalogue-assert-releasable-52dbd4fb25.md)
