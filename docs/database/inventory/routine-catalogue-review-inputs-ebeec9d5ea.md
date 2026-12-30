# catalogue.review_inputs(catalogue.adoptions,uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Recheck rights to compared items and recorded supporters before displaying or installing a decision.

**routine** · internal · `009_catalogue`

`(a catalogue.adoptions, who uuid, writing boolean) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:catalogue.input_access(uuid,uuid,boolean,uuid)`](routine-catalogue-input-access-c3c5edf70d.md)
- Reads (inferred) · [`table:access.grants`](table-access-grants.md), [`table:catalogue.match_candidates`](table-catalogue-match-candidates.md), [`table:catalogue.resolution_decisions`](table-catalogue-resolution-decisions.md), [`table:catalogue.resolution_members`](table-catalogue-resolution-members.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.preparations`](table-preparation-preparations.md)
- Target of calls (inferred) · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_preview(uuid,uuid,integer,integer)`](routine-api-adoption-preview-504089cf2f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md)
