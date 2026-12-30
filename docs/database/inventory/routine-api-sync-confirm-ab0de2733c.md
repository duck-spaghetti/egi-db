# api.sync_confirm(uuid,uuid,text[])

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Confirm a live comparison once, recording individual input errors without discarding valid rows.

**routine** · installed, consumer migration planned · `007_preparation`

`(p_preparation uuid, p_token uuid, p_keys text[] DEFAULT NULL::text[]) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_importer EXECUTE

## Caller contract

Connect through `egi_importer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

Confirm only selected keys. An identical confirmation repeats its receipt. Changed selection or stale input raises 40001. Inspect per-key failures.

### Example

```sql
SELECT * FROM api.sync_confirm(:preparation,:token,ARRAY['01']);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/07-preparation.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:cards.calendar_event_versions`](table-cards-calendar-event-versions.md), [`table:cards.calendar_versions`](table-cards-calendar-versions.md), [`table:cards.components`](table-cards-components.md), [`table:cards.contact_entries`](table-cards-contact-entries.md), [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.exception_calendars`](table-cards-exception-calendars.md), [`table:cards.location_revisions`](table-cards-location-revisions.md), [`table:cards.organization_links`](table-cards-organization-links.md), [`table:cards.organization_revisions`](table-cards-organization-revisions.md), [`table:cards.revision_territories`](table-cards-revision-territories.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:cards.service_contact_links`](table-cards-service-contact-links.md), [`table:cards.service_revisions`](table-cards-service-revisions.md), [`table:cards.value_decisions`](table-cards-value-decisions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.offer_assignments`](table-catalogue-offer-assignments.md), [`table:catalogue.territories`](table-catalogue-territories.md), [`table:geo.address_builds`](table-geo-address-builds.md), [`table:geo.civic_numbers`](table-geo-civic-numbers.md), [`table:geo.territory_revisions`](table-geo-territory-revisions.md), [`table:i18n.content_units`](table-i18n-content-units.md), [`table:preparation.acquisition_links`](table-preparation-acquisition-links.md), [`table:preparation.acquisition_records`](table-preparation-acquisition-records.md), [`table:preparation.assertions`](table-preparation-assertions.md), [`table:preparation.interpretations`](table-preparation-interpretations.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.locators`](table-preparation-locators.md), [`table:preparation.normalized_subjects`](table-preparation-normalized-subjects.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.proposals`](table-preparation-proposals.md), [`table:preparation.record_versions`](table-preparation-record-versions.md), [`table:preparation.sync_entries`](table-preparation-sync-entries.md), [`table:preparation.sync_plans`](table-preparation-sync-plans.md), [`table:preparation.sync_versions`](table-preparation-sync-versions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md), [`table:sources.suppressions`](table-sources-suppressions.md)
- Write · [`table:ai.jobs`](table-ai-jobs.md), [`table:cards.access_conditions`](table-cards-access-conditions.md), [`table:cards.addresses`](table-cards-addresses.md), [`table:cards.components`](table-cards-components.md), [`table:cards.contact_entries`](table-cards-contact-entries.md), [`table:cards.costs`](table-cards-costs.md), [`table:cards.directions`](table-cards-directions.md), [`table:cards.entities`](table-cards-entities.md), [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.exception_intervals`](table-cards-exception-intervals.md), [`table:cards.location_revisions`](table-cards-location-revisions.md), [`table:cards.offering_facts`](table-cards-offering-facts.md), [`table:cards.organization_links`](table-cards-organization-links.md), [`table:cards.organization_revisions`](table-cards-organization-revisions.md), [`table:cards.revision_territories`](table-cards-revision-territories.md), [`table:cards.schedule_calendar_links`](table-cards-schedule-calendar-links.md), [`table:cards.schedule_days`](table-cards-schedule-days.md), [`table:cards.schedule_exception_effects`](table-cards-schedule-exception-effects.md), [`table:cards.schedule_intervals`](table-cards-schedule-intervals.md), [`table:cards.schedules`](table-cards-schedules.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:cards.service_contact_links`](table-cards-service-contact-links.md), [`table:cards.service_languages`](table-cards-service-languages.md), [`table:cards.service_revisions`](table-cards-service-revisions.md), [`table:cards.value_decisions`](table-cards-value-decisions.md), [`table:cards.value_evidence`](table-cards-value-evidence.md), [`table:catalogue.assignments`](table-catalogue-assignments.md), [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.reports`](table-catalogue-reports.md), [`table:i18n.content_units`](table-i18n-content-units.md), [`table:i18n.revision_content_links`](table-i18n-revision-content-links.md), [`table:preparation.history`](table-preparation-history.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.proposals`](table-preparation-proposals.md), [`table:preparation.sync_entries`](table-preparation-sync-entries.md), [`table:preparation.sync_versions`](table-preparation-sync-versions.md), [`table:sources.registry_events`](table-sources-registry-events.md), [`table:taxonomy.assignments`](table-taxonomy-assignments.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md), [`routine:preparation.require_acquisition(uuid,uuid,boolean)`](routine-preparation-require-acquisition-8f0b7afef8.md), [`routine:preparation.sync_result(uuid)`](routine-preparation-sync-result-5f8948742d.md), [`routine:preparation.write_item(uuid,uuid,jsonb,text,text,uuid,uuid,text[])`](routine-preparation-write-item-6b0e87cf6a.md)
- Mentions (inferred) · [`table:preparation.sync_plans`](table-preparation-sync-plans.md), [`table:preparation.sync_versions`](table-preparation-sync-versions.md)
- Reads (inferred) · [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.sync_plans`](table-preparation-sync-plans.md), [`table:preparation.sync_versions`](table-preparation-sync-versions.md)
- Writes (inferred) · [`table:preparation.sync_entries`](table-preparation-sync-entries.md), [`table:preparation.sync_versions`](table-preparation-sync-versions.md)
