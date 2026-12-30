# api.transport_begin_load(text,text,text,text,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/transports.md) · [Index](inventory-api.md)

Reserve one exact edition for a single transaction using the capture manifest and normalized totals.

**routine** · planned · `003_transports`

`(p_feed text, p_version text, p_sha256 text, p_format text, p_expected jsonb) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_transport_loader EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:transports.validate_identity(text,text)`](routine-transports-validate-identity-349cd6ef40.md)
- Writes (inferred) · [`table:transports.versions`](table-transports-versions.md)
