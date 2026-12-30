# api.preparation_original(uuid,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Read an authorized original or exact named derivative from this workspace.

**routine** · planned · `007_preparation`

`(p_preparation uuid, p_acquisition uuid, p_extraction uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.require_acquisition(uuid,uuid,boolean)`](routine-preparation-require-acquisition-8f0b7afef8.md), [`routine:sources.describe_object(uuid,uuid)`](routine-sources-describe-object-f4d5269cad.md)
