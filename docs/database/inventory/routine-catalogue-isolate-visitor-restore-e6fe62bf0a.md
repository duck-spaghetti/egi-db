# catalogue.isolate_visitor_restore()

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Invalidate restored tracking codes and quarantine unverified temporary objects.

**routine** · internal · `016_visitor_contributions`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of invokes (catalogue) · [`trigger:access.restore_gate.isolate_visitors`](table-access-restore-gate.md)
- Writes (inferred) · [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
