# preparation.create_private(uuid,uuid,text,timestamp with time zone,uuid)

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Allocate a private preparation, its scope and optional protected catalogue intake.

**routine** · internal · `007_preparation` → `018_editorial_safeguards` → `020_retained_decisions`

`(who uuid, key uuid, title text, expiry timestamp with time zone, intake uuid) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md), [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.open_scope(text,uuid,uuid,text[])`](routine-access-open-scope-42e4d85b5a.md), [`routine:access.visible_text(text)`](routine-access-visible-text-c2fcc3ece2.md), [`routine:preparation.live(uuid)`](routine-preparation-live-817b6653a9.md)
- Mentions (inferred) · [`table:preparation.preparations`](table-preparation-preparations.md)
- Reads (inferred) · [`table:preparation.history`](table-preparation-history.md), [`table:preparation.preparations`](table-preparation-preparations.md)
- Target of calls (inferred) · [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.preparation_create(uuid,text,timestamp with time zone)`](routine-api-preparation-create-27eac0beb1.md), [`routine:api.report_prepare(uuid,uuid,uuid,bigint,uuid,text)`](routine-api-report-prepare-f6458f51be.md)
- Writes (inferred) · [`table:preparation.history`](table-preparation-history.md), [`table:preparation.preparations`](table-preparation-preparations.md)
