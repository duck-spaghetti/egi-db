# api.transport_version(text,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/transports.md) · [Index](inventory-api.md)

Probe one completed version by exact pair. Empty means unavailable.

**routine** · planned · `003_transports`

`(p_feed text, p_version text) → TABLE(sha256 text, manifest_format text, patterns bigint, trips bigint, departure_rows bigint, minute_count bigint)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_transport_loader EXECUTE · egi_transport_reader EXECUTE

## Connections

- Calls (inferred) · [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:transports.validate_identity(text,text)`](routine-transports-validate-identity-349cd6ef40.md)
- Reads (inferred) · [`table:transports.versions`](table-transports-versions.md)
