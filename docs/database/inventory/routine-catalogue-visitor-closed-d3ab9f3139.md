# catalogue.visitor_closed()

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Recompute closure and expiry after a parent or linked entry changes state.

**routine** · internal · `016_visitor_contributions`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Mentions (inferred) · [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md)
- Reads (inferred) · [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md)
- Target of invokes (catalogue) · [`trigger:catalogue.entries.visitor_closure`](table-catalogue-entries.md)
- Writes (inferred) · [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
