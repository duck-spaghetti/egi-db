# cards.decide(uuid,uuid,uuid,text,jsonb,uuid[],uuid,text[])

[Home](../../README.md) · [Domain](../../domains/cards.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-cards.md)

Retain field-level selection and correction evidence for one editorial revision.

**routine** · internal · `007_preparation` → `019_editorial_lineage` → `020_retained_decisions`

`(rev uuid, base uuid, who uuid, note text, choices jsonb, members uuid[] DEFAULT '{}'::uuid[], recovery uuid DEFAULT NULL::uuid, recovered_fields text[] DEFAULT '{}'::text[]) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:cards.fields(jsonb)`](routine-cards-fields-3ec6907034.md), [`routine:preparation.assertion_source(uuid,uuid,boolean)`](routine-preparation-assertion-source-d46a87c09e.md)
- Mentions (inferred) · [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.value_decisions`](table-cards-value-decisions.md)
- Reads (inferred) · [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.value_decisions`](table-cards-value-decisions.md), [`table:preparation.item_versions`](table-preparation-item-versions.md)
- Target of calls (inferred) · [`routine:catalogue.corrected(uuid,uuid,uuid,jsonb,jsonb,uuid[],text)`](routine-catalogue-corrected-fec44733b7.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
- Writes (inferred) · [`table:cards.value_decisions`](table-cards-value-decisions.md), [`table:cards.value_evidence`](table-cards-value-evidence.md)
