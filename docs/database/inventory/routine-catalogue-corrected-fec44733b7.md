# catalogue.corrected(uuid,uuid,uuid,jsonb,jsonb,uuid[],text)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Save an independently authored service revision with decisions and exact supporting inputs.

**routine** · internal · `009_catalogue` → `019_editorial_lineage`

`(cid uuid, who uuid, base uuid, doc jsonb, choices jsonb, pins uuid[], note text) → uuid`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:cards.decide(uuid,uuid,uuid,text,jsonb,uuid[],uuid,text[])`](routine-cards-decide-fdfd12113e.md), [`routine:cards.eligible(uuid)`](routine-cards-eligible-3fa6831200.md), [`routine:cards.fields(jsonb)`](routine-cards-fields-3ec6907034.md), [`routine:cards.save(text,uuid,uuid,text,uuid,jsonb,text)`](routine-cards-save-8f2f06b62b.md)
- Reads (inferred) · [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.value_decisions`](table-cards-value-decisions.md), [`table:cards.value_evidence`](table-cards-value-evidence.md), [`table:preparation.item_versions`](table-preparation-item-versions.md)
- Target of calls (inferred) · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)`](routine-api-revise-listing-59d4b2c406.md)
- Writes (inferred) · [`table:cards.value_decisions`](table-cards-value-decisions.md)
