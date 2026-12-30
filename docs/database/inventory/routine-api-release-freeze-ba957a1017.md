# api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/publication.md) · [Index](inventory-api.md)

Freeze all inputs under a request key or copy an earlier activated release for fresh review.

**routine** · installed, consumer migration planned · `011_publication`

`(p_catalogue uuid, p_request uuid, p_revision bigint, p_expected uuid, p_reason text, p_restore uuid DEFAULT NULL::uuid) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_importer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Freeze one candidate under the exact expected head. An identical request returns the same release. A restore needs fresh review and activation.

### Example

```sql
SELECT * FROM api.release_freeze(:catalogue,:request,:revision,:active,'Restore earlier content',:prior_release);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/11-publication.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.automation_policies`](table-access-automation-policies.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:access.source_admissions`](table-access-source-admissions.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.organization_links`](table-cards-organization-links.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:cards.value_decisions`](table-cards-value-decisions.md), [`table:cards.value_evidence`](table-cards-value-evidence.md), [`table:catalogue.activations`](table-catalogue-activations.md), [`table:catalogue.adoption_members`](table-catalogue-adoption-members.md), [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.identity_aliases`](table-catalogue-identity-aliases.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.release_aliases`](table-catalogue-release-aliases.md), [`table:catalogue.release_coverage`](table-catalogue-release-coverage.md), [`table:catalogue.release_dependencies`](table-catalogue-release-dependencies.md), [`table:catalogue.release_entries`](table-catalogue-release-entries.md), [`table:catalogue.release_inputs`](table-catalogue-release-inputs.md), [`table:catalogue.release_positions`](table-catalogue-release-positions.md), [`table:catalogue.release_translations`](table-catalogue-release-translations.md), [`table:catalogue.releases`](table-catalogue-releases.md), [`table:catalogue.reports`](table-catalogue-reports.md), [`table:catalogue.resolution_decisions`](table-catalogue-resolution-decisions.md), [`table:catalogue.resolution_members`](table-catalogue-resolution-members.md), [`table:catalogue.support`](table-catalogue-support.md), [`table:catalogue.taxonomy_adoptions`](table-catalogue-taxonomy-adoptions.md), [`table:catalogue.territories`](table-catalogue-territories.md), [`table:catalogue.verifications`](table-catalogue-verifications.md), [`table:geo.observations`](table-geo-observations.md), [`table:geo.position_jobs`](table-geo-position-jobs.md), [`table:geo.reviews`](table-geo-reviews.md), [`table:geo.service_coverage`](table-geo-service-coverage.md), [`table:i18n.translation_heads`](table-i18n-translation-heads.md), [`table:i18n.translation_update_requests`](table-i18n-translation-update-requests.md), [`table:preparation.acquisition_links`](table-preparation-acquisition-links.md), [`table:preparation.acquisition_records`](table-preparation-acquisition-records.md), [`table:preparation.assertions`](table-preparation-assertions.md), [`table:preparation.interpretations`](table-preparation-interpretations.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.locators`](table-preparation-locators.md), [`table:preparation.normalized_subjects`](table-preparation-normalized-subjects.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.proposals`](table-preparation-proposals.md), [`table:preparation.record_versions`](table-preparation-record-versions.md), [`table:preparation.recovery_origins`](table-preparation-recovery-origins.md), [`table:preparation.sync_entries`](table-preparation-sync-entries.md), [`table:preparation.sync_plans`](table-preparation-sync-plans.md), [`table:preparation.sync_versions`](table-preparation-sync-versions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry`](table-sources-registry.md), [`table:sources.registry_fences`](table-sources-registry-fences.md), [`table:sources.suppressions`](table-sources-suppressions.md), [`table:taxonomy.assignments`](table-taxonomy-assignments.md), [`view:catalogue.prepared_reports`](view-catalogue-prepared-reports.md), [`view:catalogue.shared_entities`](view-catalogue-shared-entities.md)
- Write · [`table:access.events`](table-access-events.md), [`table:access.grants`](table-access-grants.md), [`table:access.scopes`](table-access-scopes.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.events`](table-catalogue-events.md), [`table:catalogue.public_changes`](table-catalogue-public-changes.md), [`table:catalogue.release_aliases`](table-catalogue-release-aliases.md), [`table:catalogue.release_coverage`](table-catalogue-release-coverage.md), [`table:catalogue.release_dependencies`](table-catalogue-release-dependencies.md), [`table:catalogue.release_entries`](table-catalogue-release-entries.md), [`table:catalogue.release_inputs`](table-catalogue-release-inputs.md), [`table:catalogue.release_positions`](table-catalogue-release-positions.md), [`table:catalogue.release_translations`](table-catalogue-release-translations.md), [`table:catalogue.releases`](table-catalogue-releases.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:sources.registry`](table-sources-registry.md), [`table:sources.registry_events`](table-sources-registry-events.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:catalogue.assert_releasable(catalogue.releases,uuid)`](routine-catalogue-assert-releasable-52dbd4fb25.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.copy_release(catalogue.releases)`](routine-catalogue-copy-release-11e10d4961.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md)
- Mentions (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.releases`](table-catalogue-releases.md)
- Reads (inferred) · [`table:catalogue.activations`](table-catalogue-activations.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.releases`](table-catalogue-releases.md)
- Writes (inferred) · [`table:catalogue.releases`](table-catalogue-releases.md)
