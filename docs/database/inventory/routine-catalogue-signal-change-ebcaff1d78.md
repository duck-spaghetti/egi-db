# catalogue.signal_change()

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Raise a report when a supporting item changes under an autonomous listing.

**routine** · internal · `010_moderation`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md)
- Reads (inferred) · [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.offer_assignments`](table-catalogue-offer-assignments.md)
- Target of invokes (catalogue) · [`trigger:preparation.item_versions.changed_support`](table-preparation-item-versions.md)
- Writes (inferred) · [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.reports`](table-catalogue-reports.md)
