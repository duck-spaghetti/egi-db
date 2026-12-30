# geo.street_candidates(uuid,text)

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/references.md) · [Index](inventory-geo.md)

Internal operation under the domain owner

**routine** · internal · `005_references`

`(identifier uuid, query text) → TABLE(street_id text, tier integer, score real)`

sql · invoker · `search_path=pg_catalog, pg_temp, pg_trgm.word_similarity_threshold=0.5`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:geo.search_key(text)`](routine-geo-search-key-4c5eee6c7b.md), [`routine:geo.split_civic(text)`](routine-geo-split-civic-c1576cb91d.md)
- Reads (inferred) · [`table:geo.streets`](table-geo-streets.md)
- Target of calls (inferred) · [`routine:geo.search_results(text,text,uuid,boolean,text)`](routine-geo-search-results-567ce9f0d0.md)
