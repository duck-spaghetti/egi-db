# geo.check_receipt(jsonb,date)

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Validate source identity, size and dates for one address release input.

**routine** · internal · `005_references`

`(receipt jsonb, publication date) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:geo.begin_build(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)`](routine-geo-begin-build-6ef7af4c14.md)
