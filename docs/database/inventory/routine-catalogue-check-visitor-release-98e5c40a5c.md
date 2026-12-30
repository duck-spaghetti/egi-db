# catalogue.check_visitor_release()

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Refuse private, foreign or suppressed visitor evidence before activation.

**routine** · internal · `016_visitor_contributions` → `018_editorial_safeguards`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:catalogue.release_evidence(uuid)`](routine-catalogue-release-evidence-56d6f82e66.md), [`routine:sources.available(uuid)`](routine-sources-available-93ca378010.md), [`routine:sources.try_registry(boolean)`](routine-sources-try-registry-10286ff403.md)
- Reads (inferred) · [`table:access.source_admissions`](table-access-source-admissions.md), [`table:catalogue.adoption_members`](table-catalogue-adoption-members.md), [`table:catalogue.release_inputs`](table-catalogue-release-inputs.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md), [`view:catalogue.prepared_reports`](view-catalogue-prepared-reports.md)
- Target of invokes (catalogue) · [`trigger:catalogue.activations.visitor_release`](table-catalogue-activations.md)
