# api.catalogue_export(jsonb,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/readers.md) · [Index](inventory-api.md)

Resolve exact service and binding selections for a consumer-owned CSV serializer.

**routine** · installed, consumer migration planned · `012_readers`

`(p_snapshot jsonb, p_pairs jsonb) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_map_reader EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_map_reader`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use one `REPEATABLE READ` transaction per response. Map may use read-only mode. An editor binds the session in a writable transaction. On `40001` start a new transaction.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Send up to 500 selected identifier, version and binding triples. A stale or unrelated site raises 40001. Apply CSV escaping in the client.

### Example

```sql
SELECT * FROM api.catalogue_export(:snapshot,:selected_pairs);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/12-readers.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.contact_protection_resolutions`](table-access-contact-protection-resolutions.md), [`table:access.contact_protection_scopes`](table-access-contact-protection-scopes.md), [`table:access.contact_protections`](table-access-contact-protections.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:access.source_admissions`](table-access-source-admissions.md), [`table:access.visibility_policies`](table-access-visibility-policies.md), [`table:cards.addresses`](table-cards-addresses.md), [`table:cards.calendar_event_versions`](table-cards-calendar-event-versions.md), [`table:cards.components`](table-cards-components.md), [`table:cards.contact_entries`](table-cards-contact-entries.md), [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.exception_intervals`](table-cards-exception-intervals.md), [`table:cards.location_revisions`](table-cards-location-revisions.md), [`table:cards.organization_links`](table-cards-organization-links.md), [`table:cards.organization_revisions`](table-cards-organization-revisions.md), [`table:cards.revision_territories`](table-cards-revision-territories.md), [`table:cards.schedule_calendar_links`](table-cards-schedule-calendar-links.md), [`table:cards.schedule_days`](table-cards-schedule-days.md), [`table:cards.schedule_exception_effects`](table-cards-schedule-exception-effects.md), [`table:cards.schedule_intervals`](table-cards-schedule-intervals.md), [`table:cards.schedules`](table-cards-schedules.md), [`table:cards.service_at_location`](table-cards-service-at-location.md), [`table:cards.service_contact_links`](table-cards-service-contact-links.md), [`table:cards.service_languages`](table-cards-service-languages.md), [`table:cards.service_revisions`](table-cards-service-revisions.md), [`table:catalogue.activations`](table-catalogue-activations.md), [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.identity_aliases`](table-catalogue-identity-aliases.md), [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.moderation_withdrawals`](table-catalogue-moderation-withdrawals.md), [`table:catalogue.release_aliases`](table-catalogue-release-aliases.md), [`table:catalogue.release_coverage`](table-catalogue-release-coverage.md), [`table:catalogue.release_entries`](table-catalogue-release-entries.md), [`table:catalogue.release_translations`](table-catalogue-release-translations.md), [`table:catalogue.releases`](table-catalogue-releases.md), [`table:catalogue.support`](table-catalogue-support.md), [`table:catalogue.taxonomy_adoptions`](table-catalogue-taxonomy-adoptions.md), [`table:catalogue.territories`](table-catalogue-territories.md), [`table:catalogue.verifications`](table-catalogue-verifications.md), [`table:geo.service_coverage`](table-geo-service-coverage.md), [`table:i18n.content_units`](table-i18n-content-units.md), [`table:i18n.languages`](table-i18n-languages.md), [`table:i18n.revision_content_links`](table-i18n-revision-content-links.md), [`table:i18n.translation_heads`](table-i18n-translation-heads.md), [`table:i18n.translation_publications`](table-i18n-translation-publications.md), [`table:i18n.translations`](table-i18n-translations.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.members`](table-preparation-members.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.versions`](table-preparation-versions.md), [`table:sources.registry`](table-sources-registry.md), [`table:taxonomy.assignments`](table-taxonomy-assignments.md), [`table:taxonomy.axes`](table-taxonomy-axes.md), [`table:taxonomy.term_revisions`](table-taxonomy-term-revisions.md), [`table:taxonomy.terms`](table-taxonomy-terms.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:cards.elements(jsonb,integer)`](routine-cards-elements-7875d88ecd.md), [`routine:catalogue.assert_snapshot(jsonb,boolean)`](routine-catalogue-assert-snapshot-4f24dccb70.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md), [`routine:catalogue.present(jsonb,uuid,uuid,uuid,uuid,uuid[],text)`](routine-catalogue-present-1058ad23a2.md)
