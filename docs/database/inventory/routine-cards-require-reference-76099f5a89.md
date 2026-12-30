# cards.require_reference(uuid,text,uuid,uuid,text)

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/cards.md) · [Index](inventory-cards.md)

Enforce type and authorization for an exact related revision before linking it.

**routine** · internal · `006_cards`

`(who uuid, context text, resource uuid, rev uuid, expected_kind text) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md)
- Mentions (inferred) · [`table:cards.entity_revisions`](table-cards-entity-revisions.md)
- Reads (inferred) · [`table:access.grants`](table-access-grants.md), [`table:cards.entity_revisions`](table-cards-entity-revisions.md)
- Target of calls (inferred) · [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md), [`routine:cards.save_locations(uuid,uuid,uuid,text,uuid,jsonb)`](routine-cards-save-locations-b5381f87d9.md)
