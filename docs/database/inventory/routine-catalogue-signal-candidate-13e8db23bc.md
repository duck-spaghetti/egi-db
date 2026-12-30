# catalogue.signal_candidate()

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Create review work for a new unresolved duplicate candidate.

**routine** · internal · `010_moderation`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md)
- Mentions (inferred) · [`table:catalogue.adoptions`](table-catalogue-adoptions.md)
- Reads (inferred) · [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.listings`](table-catalogue-listings.md)
- Target of invokes (catalogue) · [`trigger:catalogue.match_candidates.new_comparison`](table-catalogue-match-candidates.md)
- Writes (inferred) · [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.reports`](table-catalogue-reports.md)
