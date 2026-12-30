# cards.fields(jsonb)

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-cards.md)

Enumerate decision paths, including binding-specific facts, in an authored document.

**routine** · internal · `007_preparation`

`(doc jsonb) → TABLE(path text, binding uuid, value jsonb)`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:cards.decide(uuid,uuid,uuid,text,jsonb,uuid[],uuid,text[])`](routine-cards-decide-fdfd12113e.md), [`routine:catalogue.corrected(uuid,uuid,uuid,jsonb,jsonb,uuid[],text)`](routine-catalogue-corrected-fec44733b7.md)
