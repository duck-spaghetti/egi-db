# geo.require_staging(uuid)

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Require the address build to be open in the current transaction.

**routine** · internal · `005_references`

`(identifier uuid) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:geo.address_builds`](table-geo-address-builds.md)
- Target of calls (inferred) · [`routine:geo.activate(uuid,uuid)`](routine-geo-activate-a0c1418ed6.md), [`routine:geo.load_accesses(uuid,jsonb)`](routine-geo-load-accesses-90484ea0a5.md), [`routine:geo.load_streets(uuid,jsonb)`](routine-geo-load-streets-fd1d5a8dd4.md)
