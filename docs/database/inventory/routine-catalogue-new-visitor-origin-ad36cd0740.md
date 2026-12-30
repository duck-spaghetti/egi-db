# catalogue.new_visitor_origin()

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Initialize the dedicated origin when creating a catalogue.

**routine** · internal · `016_visitor_contributions`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:catalogue.provision_visitor(uuid,uuid)`](routine-catalogue-provision-visitor-8f7c398629.md)
- Target of invokes (catalogue) · [`trigger:catalogue.catalogues.visitor_origin`](table-catalogue-catalogues.md)
