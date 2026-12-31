# preparation.observe(uuid,uuid,uuid,uuid,uuid,uuid,integer,jsonb,bytea,text,text,jsonb,text)

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Store a versioned input record, verified locators, assertions and optional interpretation.

**routine** · internal · `007_preparation`

`(pid uuid, who uuid, run uuid, source uuid, acquisition uuid, extraction uuid, ordinal_no integer, rec jsonb, raw bytea, encoding text, fmt text, parsed jsonb, delimiter text) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:preparation.csv_fields(text,text)`](routine-preparation-csv-fields-daf5eae9bd.md), [`routine:preparation.resolve_path(jsonb,jsonb)`](routine-preparation-resolve-path-203758d9d6.md)
- Reads (inferred) · [`table:preparation.records`](table-preparation-records.md)
- Target of calls (inferred) · [`routine:api.preparation_ingest(uuid,uuid,uuid,uuid,uuid,bytea,jsonb)`](routine-api-preparation-ingest-857755a211.md)
- Writes (inferred) · [`table:preparation.acquisition_records`](table-preparation-acquisition-records.md), [`table:preparation.assertions`](table-preparation-assertions.md), [`table:preparation.interpretations`](table-preparation-interpretations.md), [`table:preparation.locators`](table-preparation-locators.md), [`table:preparation.normalized_subjects`](table-preparation-normalized-subjects.md), [`table:preparation.proposals`](table-preparation-proposals.md), [`table:preparation.record_versions`](table-preparation-record-versions.md), [`table:preparation.records`](table-preparation-records.md)
