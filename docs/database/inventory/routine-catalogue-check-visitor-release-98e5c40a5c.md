# catalogue.check_visitor_release()

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Refuse private, foreign or suppressed visitor evidence before activation.

**routine** · internal · `016_visitor_contributions`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:sources.available(uuid)`](routine-sources-available-93ca378010.md)
- Reads (inferred) · [`table:cards.value_decisions`](table-cards-value-decisions.md), [`table:cards.value_evidence`](table-cards-value-evidence.md), [`table:catalogue.release_dependencies`](table-catalogue-release-dependencies.md), [`table:catalogue.release_entries`](table-catalogue-release-entries.md), [`table:catalogue.support`](table-catalogue-support.md), [`table:preparation.acquisition_records`](table-preparation-acquisition-records.md), [`table:preparation.assertions`](table-preparation-assertions.md), [`table:preparation.interpretations`](table-preparation-interpretations.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.locators`](table-preparation-locators.md), [`table:preparation.normalized_subjects`](table-preparation-normalized-subjects.md), [`table:preparation.proposals`](table-preparation-proposals.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
- Target of invokes (catalogue) · [`trigger:catalogue.activations.visitor_release`](table-catalogue-activations.md)
