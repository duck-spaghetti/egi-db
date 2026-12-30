# cards.one_subtype()

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Require exactly the subtype corresponding to a typed revision at constraint time.

**routine** · internal · `006_cards`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:cards.location_revisions`](table-cards-location-revisions.md), [`table:cards.organization_revisions`](table-cards-organization-revisions.md), [`table:cards.service_revisions`](table-cards-service-revisions.md)
- Target of invokes (catalogue) · [`trigger:cards.entity_revisions.one_subtype`](table-cards-entity-revisions.md)
