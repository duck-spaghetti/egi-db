# api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-api.md)

Compare a frozen selection with existing catalogue assignments, returning a token and counts.

**routine** · planned · `009_catalogue`

`(p_catalogue uuid, p_preparation uuid, p_version uuid, p_request uuid, p_expected bigint, p_pins uuid[] DEFAULT NULL::uuid[], p_detach boolean DEFAULT false, p_pairs jsonb DEFAULT '[]'::jsonb, p_source uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md), [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.check_machine(catalogue.adoptions,uuid,text)`](routine-catalogue-check-machine-cee818641b.md), [`routine:catalogue.compare(uuid,jsonb)`](routine-catalogue-compare-01ee8a08ae.md), [`routine:catalogue.input_access(uuid,uuid,boolean)`](routine-catalogue-input-access-921899d9c9.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md), [`routine:catalogue.stage_result(catalogue.adoptions)`](routine-catalogue-stage-result-b4619e3647.md), [`routine:preparation.check_pin(uuid,uuid)`](routine-preparation-check-pin-71dde4bebc.md)
- Mentions (inferred) · [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:preparation.preparations`](table-preparation-preparations.md)
- Reads (inferred) · [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.members`](table-preparation-members.md), [`table:preparation.preparations`](table-preparation-preparations.md)
- Writes (inferred) · [`table:catalogue.adoption_members`](table-catalogue-adoption-members.md), [`table:catalogue.adoptions`](table-catalogue-adoptions.md)
