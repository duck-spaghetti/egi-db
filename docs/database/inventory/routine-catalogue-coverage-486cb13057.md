# catalogue.coverage(uuid,uuid,uuid[])

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Require authorized territory references and retain the boundaries for a catalogue configuration.

**routine** · internal · `009_catalogue`

`(config uuid, who uuid, areas uuid[]) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md)
- Reads (inferred) · [`table:access.grants`](table-access-grants.md), [`table:geo.territories`](table-geo-territories.md)
- Target of calls (inferred) · [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.catalogue_settings(uuid,bigint,text[],jsonb,uuid[],text)`](routine-api-catalogue-settings-717dbf8f9b.md)
- Writes (inferred) · [`table:catalogue.territories`](table-catalogue-territories.md)
