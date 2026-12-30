# sources.check_visitor_origin()

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-sources.md)

Prevent direct original acquisition in a visitor origin.

**routine** · internal · `016_visitor_contributions`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md)
- Reads (inferred) · [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md)
- Target of invokes (catalogue) · [`trigger:sources.intents.reserved_origin`](table-sources-intents.md)
