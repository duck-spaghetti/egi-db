# api.revise_listing(uuid,uuid,uuid,jsonb,jsonb,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-api.md)

Save an independent editorial correction against an expected listing version.

**routine** · installed, consumer migration planned · `009_catalogue`

`(p_catalogue uuid, p_listing uuid, p_expected uuid, p_document jsonb, p_choices jsonb, p_reason text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Compare and update the exact listing. A first independent correction may create a new listing with an alias. Use the returned identity thereafter.

### Example

```sql
SELECT * FROM api.revise_listing(:catalogue,:listing,:version,'{"name":"Other office","original_language":"it"}','{}','Correct the title');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/09-catalogue.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:cards.calendar_event_versions`](table-cards-calendar-event-versions.md), [`table:cards.calendar_versions`](table-cards-calendar-versions.md), [`table:cards.components`](table-cards-components.md), [`table:cards.contact_entries`](table-cards-contact-entries.md), [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.exception_calendars`](table-cards-exception-calendars.md), [`table:cards.location_revisions`](table-cards-location-revisions.md), [`table:cards.organization_links`](table-cards-organization-links.md), [`table:cards.organization_revisions`](table-cards-organization-revisions.md), [`table:cards.revision_territories`](table-cards-revision-territories.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:cards.service_contact_links`](table-cards-service-contact-links.md), [`table:cards.service_revisions`](table-cards-service-revisions.md), [`table:cards.value_decisions`](table-cards-value-decisions.md), [`table:cards.value_evidence`](table-cards-value-evidence.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.exclusions`](table-catalogue-exclusions.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.offer_assignments`](table-catalogue-offer-assignments.md), [`table:catalogue.support`](table-catalogue-support.md), [`table:catalogue.taxonomy_adoptions`](table-catalogue-taxonomy-adoptions.md), [`table:geo.address_builds`](table-geo-address-builds.md), [`table:geo.civic_numbers`](table-geo-civic-numbers.md), [`table:i18n.content_units`](table-i18n-content-units.md), [`table:i18n.revision_content_links`](table-i18n-revision-content-links.md), [`table:preparation.acquisition_links`](table-preparation-acquisition-links.md), [`table:preparation.assertions`](table-preparation-assertions.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.locators`](table-preparation-locators.md), [`table:preparation.record_versions`](table-preparation-record-versions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md), [`table:sources.suppressions`](table-sources-suppressions.md), [`table:taxonomy.term_revisions`](table-taxonomy-term-revisions.md), [`view:catalogue.shared_entities`](view-catalogue-shared-entities.md)
- Write · [`table:access.events`](table-access-events.md), [`table:access.grants`](table-access-grants.md), [`table:access.scopes`](table-access-scopes.md), [`table:cards.access_conditions`](table-cards-access-conditions.md), [`table:cards.addresses`](table-cards-addresses.md), [`table:cards.components`](table-cards-components.md), [`table:cards.contact_entries`](table-cards-contact-entries.md), [`table:cards.costs`](table-cards-costs.md), [`table:cards.directions`](table-cards-directions.md), [`table:cards.entities`](table-cards-entities.md), [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.exception_intervals`](table-cards-exception-intervals.md), [`table:cards.location_revisions`](table-cards-location-revisions.md), [`table:cards.offering_facts`](table-cards-offering-facts.md), [`table:cards.organization_links`](table-cards-organization-links.md), [`table:cards.organization_revisions`](table-cards-organization-revisions.md), [`table:cards.revision_territories`](table-cards-revision-territories.md), [`table:cards.schedule_calendar_links`](table-cards-schedule-calendar-links.md), [`table:cards.schedule_days`](table-cards-schedule-days.md), [`table:cards.schedule_exception_effects`](table-cards-schedule-exception-effects.md), [`table:cards.schedule_intervals`](table-cards-schedule-intervals.md), [`table:cards.schedules`](table-cards-schedules.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:cards.service_contact_links`](table-cards-service-contact-links.md), [`table:cards.service_languages`](table-cards-service-languages.md), [`table:cards.service_revisions`](table-cards-service-revisions.md), [`table:cards.value_decisions`](table-cards-value-decisions.md), [`table:cards.value_evidence`](table-cards-value-evidence.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.events`](table-catalogue-events.md), [`table:catalogue.exclusions`](table-catalogue-exclusions.md), [`table:catalogue.identity_aliases`](table-catalogue-identity-aliases.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.moderation_withdrawals`](table-catalogue-moderation-withdrawals.md), [`table:catalogue.offer_assignments`](table-catalogue-offer-assignments.md), [`table:catalogue.public_changes`](table-catalogue-public-changes.md), [`table:catalogue.public_state`](table-catalogue-public-state.md), [`table:catalogue.support`](table-catalogue-support.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:i18n.content_units`](table-i18n-content-units.md), [`table:i18n.revision_content_links`](table-i18n-revision-content-links.md), [`table:i18n.translation_update_requests`](table-i18n-translation-update-requests.md), [`table:sources.registry`](table-sources-registry.md), [`table:sources.registry_events`](table-sources-registry-events.md), [`table:taxonomy.assignments`](table-taxonomy-assignments.md)

## Connections

- Calls (inferred) · [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.corrected(uuid,uuid,uuid,jsonb,jsonb,uuid[],text)`](routine-catalogue-corrected-fec44733b7.md), [`routine:catalogue.install_group(uuid,uuid,uuid,uuid,uuid[],uuid[],text)`](routine-catalogue-install-group-1f2b69d619.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md), [`routine:catalogue.refresh_requests(uuid)`](routine-catalogue-refresh-requests-3e1608131c.md)
- Reads (inferred) · [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.support`](table-catalogue-support.md)
