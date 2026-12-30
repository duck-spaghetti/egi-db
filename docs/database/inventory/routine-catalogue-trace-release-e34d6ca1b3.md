# catalogue.trace_release(uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Trace frozen observations and optionally recheck the exact selected report pins at activation.

**routine** · internal · `019_editorial_lineage` → `020_retained_decisions`

`(rid uuid, check_reports boolean) → TABLE(source_id uuid, acquisition_id uuid)`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:catalogue.field_history(uuid[],boolean)`](routine-catalogue-field-history-cbb9144550.md), [`routine:catalogue.input_history(uuid[])`](routine-catalogue-input-history-d6fcc7c8e2.md), [`routine:catalogue.intake_ready(uuid,uuid)`](routine-catalogue-intake-ready-b0f2a29599.md)
- Reads (inferred) · [`table:ai.jobs`](table-ai-jobs.md), [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.value_evidence`](table-cards-value-evidence.md), [`table:catalogue.release_dependencies`](table-catalogue-release-dependencies.md), [`table:catalogue.release_entries`](table-catalogue-release-entries.md), [`table:catalogue.releases`](table-catalogue-releases.md), [`table:preparation.acquisition_records`](table-preparation-acquisition-records.md), [`table:preparation.assertions`](table-preparation-assertions.md), [`table:preparation.interpretations`](table-preparation-interpretations.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.locators`](table-preparation-locators.md), [`table:preparation.normalized_subjects`](table-preparation-normalized-subjects.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.proposals`](table-preparation-proposals.md), [`table:preparation.sync_entries`](table-preparation-sync-entries.md), [`table:preparation.sync_plans`](table-preparation-sync-plans.md), [`table:preparation.sync_versions`](table-preparation-sync-versions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`view:catalogue.prepared_reports`](view-catalogue-prepared-reports.md)
- Target of calls (inferred) · [`routine:catalogue.release_evidence(uuid)`](routine-catalogue-release-evidence-56d6f82e66.md), [`routine:catalogue.release_origins(uuid)`](routine-catalogue-release-origins-78af6e0918.md)
