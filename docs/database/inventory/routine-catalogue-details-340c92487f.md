# catalogue.details(jsonb,uuid,uuid,uuid,jsonb)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/readers.md) · [Index](inventory-catalogue.md)

Build a permitted subset of delivery facts for the whole service or a specific site.

**routine** · internal · `012_readers`

`(ctx jsonb, lid uuid, rev uuid, bid uuid, facts jsonb) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:catalogue.contacts(jsonb,uuid,uuid,uuid,boolean)`](routine-catalogue-contacts-1bd7eba4db.md), [`routine:catalogue.weekly(uuid,uuid,jsonb)`](routine-catalogue-weekly-9d13a0a893.md)
- Target of calls (inferred) · [`routine:catalogue.places(jsonb,uuid,uuid,boolean)`](routine-catalogue-places-f78287aa35.md), [`routine:catalogue.present(jsonb,uuid,uuid,uuid,uuid,uuid[],text)`](routine-catalogue-present-1058ad23a2.md)
