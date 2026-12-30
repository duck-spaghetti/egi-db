# catalogue.provision_visitor(uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Create the scoped source and default policy for a single catalogue.

**routine** · internal · `016_visitor_contributions`

`(cid uuid, creator uuid) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.open_scope(text,uuid,uuid,text[])`](routine-access-open-scope-42e4d85b5a.md)
- Target of calls (inferred) · [`routine:catalogue.new_visitor_origin()`](routine-catalogue-new-visitor-origin-ad36cd0740.md)
- Writes (inferred) · [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:sources.registry`](table-sources-registry.md)
