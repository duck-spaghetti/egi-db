# geo.load_streets(uuid,jsonb)

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Validate and add street reference rows to an open address build.

**routine** · internal · `005_references`

`(identifier uuid, rows jsonb) → bigint`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:geo.require_staging(uuid)`](routine-geo-require-staging-4b55644912.md)
- Reads (inferred) · [`table:geo.address_builds`](table-geo-address-builds.md)
- Target of calls (inferred) · [`routine:api.address_load_streets(uuid,jsonb)`](routine-api-address-load-streets-1e50ab3b66.md)
- Writes (inferred) · [`table:geo.streets`](table-geo-streets.md)
