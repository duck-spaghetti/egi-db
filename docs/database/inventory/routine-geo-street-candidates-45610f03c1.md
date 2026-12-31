# geo.street_candidates(uuid,text)

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Rank bounded street matches by exact, prefix and word similarity within one build.

**routine** · internal · `005_references`

`(identifier uuid, query text) → TABLE(street_id text, tier integer, score real)`

sql · invoker · `search_path=pg_catalog, pg_temp, pg_trgm.word_similarity_threshold=0.5`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:geo.search_key(text)`](routine-geo-search-key-4c5eee6c7b.md), [`routine:geo.split_civic(text)`](routine-geo-split-civic-c1576cb91d.md)
- Reads (inferred) · [`table:geo.streets`](table-geo-streets.md)
- Target of calls (inferred) · [`routine:geo.suggest(text,text,uuid,boolean,text)`](routine-geo-suggest-61579bb3ac.md)
