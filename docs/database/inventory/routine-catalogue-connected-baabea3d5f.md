# catalogue.connected(uuid,uuid[],uuid[])

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Require one connected set of comparison cases before merging source offers with current listings.

**routine** · internal · `009_catalogue`

`(aid uuid, items uuid[], identities uuid[]) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:catalogue.proposed(uuid)`](routine-catalogue-proposed-039e4d4933.md)
- Reads (inferred) · [`table:catalogue.match_candidates`](table-catalogue-match-candidates.md)
- Target of calls (inferred) · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md)
