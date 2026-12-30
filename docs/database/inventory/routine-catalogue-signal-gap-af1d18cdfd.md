# catalogue.signal_gap()

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Record a discrepancy from a confirmed synchronization outcome.

**routine** · internal · `010_moderation`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md)
- Mentions (inferred) · [`table:preparation.sync_versions`](table-preparation-sync-versions.md)
- Reads (inferred) · [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.offer_assignments`](table-catalogue-offer-assignments.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.sync_versions`](table-preparation-sync-versions.md)
- Target of invokes (catalogue) · [`trigger:preparation.sync_entries.sync_discrepancy`](table-preparation-sync-entries.md)
- Writes (inferred) · [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.reports`](table-catalogue-reports.md)
