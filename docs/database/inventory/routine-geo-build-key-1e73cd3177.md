# geo.build_key(date,text,text,text,text)

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Compute a reproducible build identity from the publication, source digests and processing versions.

**routine** · internal · `005_references`

`(publication date, street_hash text, access_hash text, mapping text, normalization text) → text`

sql · invoker · `search_path=pg_catalog, pg_temp, DateStyle=ISO, YMD`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:geo.begin_build(date,jsonb,jsonb,bigint,bigint,text,text,jsonb)`](routine-geo-begin-build-6ef7af4c14.md)
