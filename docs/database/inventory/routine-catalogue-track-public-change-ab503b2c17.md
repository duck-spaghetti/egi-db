# catalogue.track_public_change()

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Append the event that makes a public selection or protection change observable to consumers.

**routine** · internal · `011_publication`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of invokes (catalogue) · [`trigger:catalogue.catalogues.public_change`](table-catalogue-catalogues.md)
- Writes (inferred) · [`table:catalogue.public_changes`](table-catalogue-public-changes.md)
