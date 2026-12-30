# catalogue.automated(uuid,uuid,uuid,text)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Check scoped machine delegation for the requested source and operation.

**routine** · internal · `009_catalogue`

`(cid uuid, who uuid, src uuid, op text) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md)
- Reads (inferred) · [`table:access.automation_policies`](table-access-automation-policies.md), [`table:access.source_admissions`](table-access-source-admissions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.territories`](table-catalogue-territories.md)
- Target of calls (inferred) · [`routine:catalogue.check_machine(catalogue.adoptions,uuid,text)`](routine-catalogue-check-machine-cee818641b.md)
