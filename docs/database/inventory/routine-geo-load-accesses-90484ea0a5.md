# geo.load_accesses(uuid,jsonb)

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Internal operation under the domain owner

**routine** · internal · `005_references`

`(identifier uuid, rows jsonb) → bigint`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:geo.require_staging(uuid)`](routine-geo-require-staging-4b55644912.md)
- Target of calls (inferred) · [`routine:api.address_load_civics(uuid,jsonb)`](routine-api-address-load-civics-eba2b839f3.md)
- Writes (inferred) · [`table:geo.civic_numbers`](table-geo-civic-numbers.md)
