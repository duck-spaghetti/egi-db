# cards.closure(uuid)

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Internal operation under the domain owner

**routine** · internal · `006_cards`

`(rev uuid) → TABLE(revision_id uuid)`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:cards.organization_links`](table-cards-organization-links.md), [`table:cards.service_at_location`](table-cards-service-at-location.md)
