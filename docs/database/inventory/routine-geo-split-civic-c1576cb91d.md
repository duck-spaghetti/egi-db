# geo.split_civic(text)

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Separate a plausible trailing civic from a street query without losing the supplied text.

**routine** · internal · `005_references`

`(value text) → text[]`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:geo.street_candidates(uuid,text)`](routine-geo-street-candidates-45610f03c1.md), [`routine:geo.suggest(text,text,uuid,boolean,text)`](routine-geo-suggest-61579bb3ac.md)
