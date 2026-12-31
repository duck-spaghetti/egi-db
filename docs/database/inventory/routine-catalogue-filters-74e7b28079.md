# catalogue.filters(jsonb)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/readers.md) · [Index](inventory-catalogue.md)

Validate supported search criteria before evaluating the selection.

**routine** · internal · `012_readers`

`(f jsonb) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md)
- Target of calls (inferred) · [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md)
