# transports.require_finish()

[Home](../../README.md) · [Domain](../../domains/transports.md) · [Contract](../../contracts/transports.md) · [Index](inventory-transports.md)

Internal operation under the domain owner

**routine** · internal · `003_transports`

`() → trigger`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:transports.versions`](table-transports-versions.md)
- Target of invokes (catalogue) · [`trigger:transports.versions.finish_required`](table-transports-versions.md)
