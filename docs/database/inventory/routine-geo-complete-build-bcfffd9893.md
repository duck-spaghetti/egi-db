# geo.complete_build()

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Prevent an unfinished address build from being committed.

**routine** · internal · `005_references`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:geo.address_builds`](table-geo-address-builds.md)
- Target of invokes (catalogue) · [`trigger:geo.address_builds.complete_build`](table-geo-address-builds.md)
