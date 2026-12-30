# geo.pin(uuid)

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Resolve the active address snapshot and reject a stale expectation.

**routine** · internal · `005_references`

`(expected uuid DEFAULT NULL::uuid) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:geo.active_address_builds`](table-geo-active-address-builds.md)
- Target of calls (inferred) · [`routine:api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)`](routine-api-position-request-5705967ce8.md), [`routine:geo.address_source(text,text,uuid,boolean)`](routine-geo-address-source-a7056f890f.md), [`routine:geo.require_job(uuid,uuid,uuid)`](routine-geo-require-job-7f53ea347b.md), [`routine:geo.suggest(text,text,uuid,boolean,text)`](routine-geo-suggest-61579bb3ac.md)
