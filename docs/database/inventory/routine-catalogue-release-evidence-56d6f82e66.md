# catalogue.release_evidence(uuid)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/editorial.md) · [Index](inventory-catalogue.md)

Exact applied observations behind selected revisions, including unresolved origins as a denial sentinel.

**routine** · internal · `018_editorial_safeguards` → `019_editorial_lineage`

`(rid uuid) → TABLE(source_id uuid, acquisition_id uuid)`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:catalogue.trace_release(uuid,boolean)`](routine-catalogue-trace-release-e34d6ca1b3.md)
- Target of calls (inferred) · [`routine:catalogue.check_visitor_release()`](routine-catalogue-check-visitor-release-98e5c40a5c.md)
