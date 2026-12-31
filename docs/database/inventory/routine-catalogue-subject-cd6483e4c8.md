# catalogue.subject(jsonb,uuid)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/readers.md) · [Index](inventory-catalogue.md)

Resolve an exact scoped ID or a permitted historical alias under the requested snapshot.

**routine** · internal · `012_readers`

`(ctx jsonb, id uuid) → uuid`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:catalogue.release_aliases`](table-catalogue-release-aliases.md)
- Target of calls (inferred) · [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md)
