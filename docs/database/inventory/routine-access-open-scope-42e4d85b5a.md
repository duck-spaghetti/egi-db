# access.open_scope(text,uuid,uuid,text[])

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Register a new resource and grant the creator an explicit set of initial capabilities.

**routine** · internal · `002_access`

`(domain text, target uuid, creator uuid, rights text[]) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.source_register(uuid,jsonb)`](routine-api-source-register-03b4777eb6.md), [`routine:api.territory_save(text,uuid,text,jsonb)`](routine-api-territory-save-1a49991a5e.md), [`routine:catalogue.provision_visitor(uuid,uuid)`](routine-catalogue-provision-visitor-8f7c398629.md), [`routine:preparation.create_private(uuid,uuid,text,timestamp with time zone,uuid)`](routine-preparation-create-private-fa32fec6b3.md)
- Writes (inferred) · [`table:access.events`](table-access-events.md), [`table:access.grants`](table-access-grants.md), [`table:access.scopes`](table-access-scopes.md)
