# catalogue.stage_result(catalogue.adoptions)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Return the current comparison token, selected member count and unresolved work for an adoption.

**routine** · internal · `009_catalogue`

`(x catalogue.adoptions) → jsonb`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:catalogue.adoption_members`](table-catalogue-adoption-members.md), [`table:catalogue.match_candidates`](table-catalogue-match-candidates.md)
- Target of calls (inferred) · [`routine:api.adoption_preview(uuid,uuid,integer,integer)`](routine-api-adoption-preview-504089cf2f.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.catalogue_overview(uuid)`](routine-api-catalogue-overview-487dbca362.md)
