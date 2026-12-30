# geo.activate(uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Verify loaded reference counts and switch the active build using its expected predecessor.

**routine** · internal · `005_references`

`(identifier uuid, expected_active uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:geo.require_staging(uuid)`](routine-geo-require-staging-4b55644912.md), [`routine:geo.status()`](routine-geo-status-5aa2238e32.md)
- Mentions (inferred) · [`table:geo.address_builds`](table-geo-address-builds.md)
- Reads (inferred) · [`table:geo.active_address_builds`](table-geo-active-address-builds.md), [`table:geo.address_builds`](table-geo-address-builds.md), [`table:geo.civic_numbers`](table-geo-civic-numbers.md), [`table:geo.streets`](table-geo-streets.md)
- Target of calls (inferred) · [`routine:api.address_activate(uuid,uuid)`](routine-api-address-activate-2b8d67cadc.md)
- Writes (inferred) · [`table:geo.active_address_builds`](table-geo-active-address-builds.md), [`table:geo.address_builds`](table-geo-address-builds.md), [`table:geo.civic_numbers`](table-geo-civic-numbers.md), [`table:geo.streets`](table-geo-streets.md)
