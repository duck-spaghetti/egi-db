# sources.check_visitor_key()

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-sources.md)

Prevent normal storage paths from claiming a reserved quarantine key.

**routine** · internal · `016_visitor_contributions`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md)
- Reads (inferred) · [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
- Target of invokes (catalogue) · [`trigger:sources.storage_locations.reserved_key`](table-sources-storage-locations.md)
