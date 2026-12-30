# geo.civic_label(text,text,text,text,text)

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Render a source civic, metric or unnumbered address without inventing a house number.

**routine** · internal · `005_references`

`(number text, exponent text, specificity text, metric text, snc text) → text`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:geo.address_source(text,text,uuid,boolean)`](routine-geo-address-source-a7056f890f.md), [`routine:geo.suggest(text,text,uuid,boolean,text)`](routine-geo-suggest-61579bb3ac.md)
