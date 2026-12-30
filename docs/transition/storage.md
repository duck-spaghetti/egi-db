# From the table proposal to installed storage

[Home](../README.md) · [Retirement decisions](decisions.md) · [Installed inventory](../database/inventory/README.md)

The design listed **172** candidates. **144** became tables with the
proposed names, **26** were consolidated or moved, one is a view and
one is deferred. There are also **24** supporting tables, giving **168**
application tables and **one** view in the installed database. HSDS is
a set of read-only projections implemented by routines.

The change column names the first installed owner. Several commands
use the same table in later changes. Follow the links for precise keys,
dependencies and examples. A grouping decision is an internal storage
choice. Only [the API](../contracts/README.md) is a consumer contract.

## Candidate dispositions

| Proposed relation | Change | Installed owner | Reason |
| --- | --- | --- | --- |
| `access.actors` | 002 | [`access.actors`](../database/inventory/table-access-actors.md) | One human or service principal. A machine login must match both its name and its original role OID. |
| `access.identities` | 002 | [`access.identities`](../database/inventory/table-access-identities.md) | Password material or OIDC identity and optional second factor. Broker only. |
| `access.accounts` | 002 | [`access.accounts`](../database/inventory/table-access-accounts.md) | Editorial account invited by an administrator. The person behind a shared login is an actor. |
| `access.sessions` | 002 | [`access.sessions`](../database/inventory/table-access-sessions.md) | One broker-authenticated sign-in, idle for at most 8 hours, hard expiry after 14 days. |
| `access.request_actors` | 002 | [`access.request_actors`](../database/inventory/table-access-request-actors.md) | One verified session binding per transaction. A request cannot switch user, purpose or target. |
| `access.invitations` | 002 | [`access.invitations`](../database/inventory/table-access-invitations.md) | Single-use, 48-hour invitation with only a token hash. Reissue revokes earlier invitations. |
| `access.grants` | 002 | [`access.grants`](../database/inventory/table-access-grants.md) | One current capability for one actor at a registered scope. Absence denies access. |
| `access.automation_policies` | 002 | [`access.automation_policies`](../database/inventory/table-access-automation-policies.md) | Versioned, explicit delegation for one machine, source, catalogue, operation and territory. |
| `access.visibility_policies` | 002 | [`access.visibility_policies`](../database/inventory/table-access-visibility-policies.md) | Immediate masking decisions applied to current and historical presentations. |
| `access.source_admissions` | 002 | [`access.source_admissions`](../database/inventory/table-access-source-admissions.md) | Current publication authorization for a source, distinct from its registration. |
| `access.events` | 002 | [`access.events`](../database/inventory/table-access-events.md) | Append-only identity and permission change history without credentials. |
| `access.contact_protections` | 002 | [`access.contact_protections`](../database/inventory/table-access-contact-protections.md) | One normalized private number or an uncertainty hold on behalf of one origin. |
| `access.contact_protection_scopes` | 002 | [`access.contact_protection_scopes`](../database/inventory/table-access-contact-protection-scopes.md) | Sticky propagation of a protection to an affected service identity. |
| `access.contact_protection_resolutions` | 002 | [`access.contact_protection_resolutions`](../database/inventory/table-access-contact-protection-resolutions.md) | An accountable release of one protection application only. |
| `transports.versions` | 003 | [`transports.versions`](../database/inventory/table-transports-versions.md) | One captured feed edition. Totals declared at begin become verified counts on successful finish. |
| `transports.patterns` | 003 | [`transports.patterns`](../database/inventory/table-transports-patterns.md) | One route, direction and destination tuple in one edition. Empty labels are significant. |
| `transports.trips` | 003 | [`transports.trips`](../database/inventory/table-transports-trips.md) | One exported GTFS trip including trips with no departures, for realtime direction lookup. |
| `transports.departures` | 003 | [`transports.departures`](../database/inventory/table-transports-departures.md) | One sorted boarding list for an edition, stop, pattern and service day identifier. |
| `sources.registry` | 004 | [`sources.registry`](../database/inventory/table-sources-registry.md) | Registered source metadata, separate from publication consent and private documents. |
| `sources.resources` | 004 | [`sources.resources`](../database/inventory/table-sources-resources.md) | One monitored upstream document or stream belonging to a source. |
| `sources.acquisitions` | 004 | [`sources.acquisitions`](../database/inventory/table-sources-acquisitions.md) | One observed copy of a resource. Equal bytes can have independent histories. |
| `sources.extractions` | 004 | [`sources.extractions`](../database/inventory/table-sources-extractions.md) | One derived document version produced from an exact acquisition. |
| `sources.contents` | 004 | [`sources.contents`](../database/inventory/table-sources-contents.md) | Verified bytes identified by source and digest with a fixed size. |
| `sources.storage_locations` | 004 | [`sources.storage_locations`](../database/inventory/table-sources-storage-locations.md) | Private location of verified bytes, including independent recovery locations. |
| `sources.uses` | 004 | [`sources.uses`](../database/inventory/table-sources-uses.md) | Retention claim by a consumer or operator, with explicit release. |
| `sources.suppressions` | 004 | [`sources.suppressions`](../database/inventory/table-sources-suppressions.md) | Permanent denial of ordinary access to a specific acquisition. |
| `sources.intents` | 004 | [`sources.intents`](../database/inventory/table-sources-intents.md) | Durable original or extraction request with lifecycle and replay receipt. |
| `sources.flow_intents` | 004, 007 | [`sources.intents`](../database/inventory/table-sources-intents.md), [`preparation.requests`](../database/inventory/table-preparation-requests.md) | Keep upload and extraction requests together, and workflow retries at the preparation boundary. |
| `sources.cm_aliases` | 004 | [`sources.cm_aliases`](../database/inventory/table-sources-cm-aliases.md) | Immutable historical archive mapping to an acquisition and optional extraction. |
| `sources.backup_sets` | 004 | [`sources.backup_sets`](../database/inventory/table-sources-backup-sets.md) | Protective fence before export and verified secondary receipt after completion. |
| `sources.backup_contents` | 004 | [`sources.backup_contents`](../database/inventory/table-sources-backup-contents.md) | Content membership frozen with the dump snapshot. |
| `sources.registry_events` | 004 | [`sources.registry_events`](../database/inventory/table-sources-registry-events.md) | Irreversible history of revoked grants, disabled principals and suppressions. |
| `sources.registry_fences` | 004 | [`sources.registry_fences`](../database/inventory/table-sources-registry-fences.md) | One secondary-first permission transaction and acknowledgement. |
| `sources.restore_gate` | 002 | [`access.restore_gate`](../database/inventory/table-access-restore-gate.md) | All logins need the same closure check before any evidence or consumer read. |
| `geo.territories` | 005 | [`geo.territories`](../database/inventory/table-geo-territories.md) | Named area with a pointer to its currently selected shape. |
| `geo.territory_revisions` | 005 | [`geo.territory_revisions`](../database/inventory/table-geo-territory-revisions.md) | One name and optional boundary at an exact version. |
| `geo.address_datasets` | 005 | [`geo.address_builds`](../database/inventory/table-geo-address-builds.md), [`geo.active_address_builds`](../database/inventory/table-geo-active-address-builds.md) | One checked ANNCSU dataset for Rome. The build carries its identity and the singleton selects a version. |
| `geo.address_builds` | 005 | [`geo.address_builds`](../database/inventory/table-geo-address-builds.md) | One Rome ANNCSU build, source receipts and transformation versions. |
| `geo.active_address_builds` | 005 | [`geo.active_address_builds`](../database/inventory/table-geo-active-address-builds.md) | Compare-and-swap pointer for the Rome reference dataset. |
| `geo.streets` | 005 | [`geo.streets`](../database/inventory/table-geo-streets.md) | One official street and its optional representative entrance. |
| `geo.civic_numbers` | 005 | [`geo.civic_numbers`](../database/inventory/table-geo-civic-numbers.md) | Source civic entry including incomplete and unlocated addresses. |
| `geo.civic_positions` | 005, 010 | [`geo.civic_numbers`](../database/inventory/table-geo-civic-numbers.md), [`geo.observations`](../database/inventory/table-geo-observations.md) | Keep imported reference coordinates on their civic and later positioning evidence as observations. |
| `taxonomy.vocabularies` | 005 | [`taxonomy.vocabularies`](../database/inventory/table-taxonomy-vocabularies.md) | Stable vocabulary independent of publication. |
| `taxonomy.vocabulary_revisions` | 005 | [`taxonomy.releases`](../database/inventory/table-taxonomy-releases.md) | A sealed version contains its name, body and optional predecessor. |
| `taxonomy.axes` | 005 | [`taxonomy.axes`](../database/inventory/table-taxonomy-axes.md) | One dimension within a vocabulary. |
| `taxonomy.terms` | 005 | [`taxonomy.terms`](../database/inventory/table-taxonomy-terms.md) | Stable concept code within one axis. |
| `taxonomy.term_revisions` | 005 | [`taxonomy.term_revisions`](../database/inventory/table-taxonomy-term-revisions.md) | One term definition and effective interval in a release. |
| `taxonomy.broader_links` | 005 | [`taxonomy.broader_links`](../database/inventory/table-taxonomy-broader-links.md) | One directed edge to a broader term in the same edition. Cycles are rejected. |
| `taxonomy.releases` | 005 | [`taxonomy.releases`](../database/inventory/table-taxonomy-releases.md) | One sealed vocabulary release and its immutable producer inputs. |
| `taxonomy.release_axes` | 005 | [`taxonomy.release_axes`](../database/inventory/table-taxonomy-release-axes.md) | Exact membership and label of an axis in a release. |
| `taxonomy.release_terms` | 005 | [`taxonomy.term_revisions`](../database/inventory/table-taxonomy-term-revisions.md) | A revision already identifies its release and axis, so it establishes membership. |
| `taxonomy.source_mappings` | 005 | [`taxonomy.source_mappings`](../database/inventory/table-taxonomy-source-mappings.md) | Original producer label mapped to an exact released term. |
| `i18n.languages` | 005 | [`i18n.languages`](../database/inventory/table-i18n-languages.md) | Available language and writing direction, separate from service delivery. |
| `i18n.content_units` | 005 | [`i18n.content_units`](../database/inventory/table-i18n-content-units.md) | One exact original in its source language for an entity field or a term label. |
| `i18n.translations` | 005 | [`i18n.translations`](../database/inventory/table-i18n-translations.md) | A human or machine candidate for an exact original in one catalogue. |
| `i18n.translation_heads` | 005 | [`i18n.translation_heads`](../database/inventory/table-i18n-translation-heads.md) | Current approved wording per catalogue, original text and target language. |
| `i18n.translation_reviews` | 005 | [`i18n.translation_reviews`](../database/inventory/table-i18n-translation-reviews.md) | One accountable review per translation proposal. |
| `i18n.translation_publications` | 005 | [`i18n.translation_publications`](../database/inventory/table-i18n-translation-publications.md) | Approved wording eligible for the next frozen catalogue selection. |
| `i18n.translation_update_requests` | 005 | [`i18n.translation_update_requests`](../database/inventory/table-i18n-translation-update-requests.md) | Selected entity fields and adopted term labels with translation work in this catalogue. |
| `cards.entities` | 006 | [`cards.entities`](../database/inventory/table-cards-entities.md) | One stable typed entity identity with no global current head. |
| `cards.entity_revisions` | 006 | [`cards.entity_revisions`](../database/inventory/table-cards-entity-revisions.md) | One immutable description in its owning scope, with exact prior and attributed reason. |
| `cards.organizations` | 006 | [`cards.entities`](../database/inventory/table-cards-entities.md), [`cards.organization_revisions`](../database/inventory/table-cards-organization-revisions.md) | Stable identity is typed in the common registry. Each organization revision has its own subtype. |
| `cards.organization_revisions` | 006 | [`cards.organization_revisions`](../database/inventory/table-cards-organization-revisions.md) | Organization-only fields for one typed revision. |
| `cards.locations` | 006 | [`cards.entities`](../database/inventory/table-cards-entities.md), [`cards.location_revisions`](../database/inventory/table-cards-location-revisions.md) | Use the common identity and the location subtype for the exact revision. |
| `cards.location_revisions` | 006 | [`cards.location_revisions`](../database/inventory/table-cards-location-revisions.md) | Facility fields, independent of addresses or reviewed coordinates. |
| `cards.services` | 006 | [`cards.entities`](../database/inventory/table-cards-entities.md), [`cards.service_revisions`](../database/inventory/table-cards-service-revisions.md) | Use the common identity and typed service data. A listing keeps its independent identity. |
| `cards.service_revisions` | 006 | [`cards.service_revisions`](../database/inventory/table-cards-service-revisions.md) | Delivery, declared status and editorial fields of a service revision. |
| `cards.components` | 006 | [`cards.components`](../database/inventory/table-cards-components.md) | Stable common or site-specific fact identity and position. |
| `cards.revision_extensions` | 006 | [`cards.entity_revisions`](../database/inventory/table-cards-entity-revisions.md) | Keep the private extension object in the original body. Public projections use a field allowlist. |
| `cards.revision_territories` | 006 | [`cards.revision_territories`](../database/inventory/table-cards-revision-territories.md) | Declared scope of this entity revision. Separate from catalogue coverage. |
| `cards.offering_facts` | 006 | [`cards.offering_facts`](../database/inventory/table-cards-offering-facts.md) | Declared prestation and namespace-preserving source codes. |
| `cards.access_conditions` | 006 | [`cards.access_conditions`](../database/inventory/table-cards-access-conditions.md) | A typed admission or audience condition. |
| `cards.service_languages` | 006 | [`cards.service_languages`](../database/inventory/table-cards-service-languages.md) | Language in which the service is delivered. |
| `cards.addresses` | 006 | [`cards.addresses`](../database/inventory/table-cards-addresses.md) | One structured location address and optional reference match. |
| `cards.contact_entries` | 006 | [`cards.contact_entries`](../database/inventory/table-cards-contact-entries.md) | One channel and value with explicit visibility intent. |
| `cards.service_contact_links` | 006 | [`cards.service_contact_links`](../database/inventory/table-cards-service-contact-links.md) | Explicit reuse of a contact belonging to a linked organization. |
| `cards.location_organizations` | 006 | [`cards.organization_links`](../database/inventory/table-cards-organization-links.md) | The link owner and role distinguish a host from a provider. |
| `cards.service_organizations` | 006 | [`cards.organization_links`](../database/inventory/table-cards-organization-links.md) | The same exact-revision link supports providers and per-site roles. |
| `cards.service_at_location` | 006 | [`cards.service_at_location`](../database/inventory/table-cards-service-at-location.md) | Versioned site relationship and override keys. No primary site is implied. |
| `cards.site_details` | 006 | [`cards.service_at_location`](../database/inventory/table-cards-service-at-location.md), [`cards.components`](../database/inventory/table-cards-components.md) | Keep overrides on the binding. Normalize typed components and preserve explicit empty arrays. |
| `cards.schedules` | 006 | [`cards.schedules`](../database/inventory/table-cards-schedules.md) | Local-clock rule for a service, intake, facility, organization or contact. |
| `cards.schedule_days` | 006 | [`cards.schedule_days`](../database/inventory/table-cards-schedule-days.md) | Coverage and certainty for one declared weekday. |
| `cards.schedule_intervals` | 006 | [`cards.schedule_intervals`](../database/inventory/table-cards-schedule-intervals.md) | Half-open interval on a declared start day, including overnight periods. |
| `cards.schedule_calendar_links` | 006 | [`cards.schedule_calendar_links`](../database/inventory/table-cards-schedule-calendar-links.md) | Exact shared calendar version adopted by a schedule. |
| `cards.schedule_exception_effects` | 006 | [`cards.schedule_exception_effects`](../database/inventory/table-cards-schedule-exception-effects.md) | Interpreted effect of a confirmed event on one schedule. |
| `cards.exception_calendars` | 006 | [`cards.exception_calendars`](../database/inventory/table-cards-exception-calendars.md) | Shared calendar, optionally bounded to one territory. |
| `cards.exception_intervals` | 006 | [`cards.exception_intervals`](../database/inventory/table-cards-exception-intervals.md) | Additional or replacement civil-clock interval on an event day. |
| `cards.calendar_event_versions` | 006 | [`cards.calendar_event_versions`](../database/inventory/table-cards-calendar-event-versions.md) | Exact advisory or confirmed event and inclusive dates. |
| `taxonomy.assignments` | 006 | [`taxonomy.assignments`](../database/inventory/table-taxonomy-assignments.md) | One term from a precise vocabulary release applied to a service revision. |
| `i18n.revision_content_links` | 006 | [`i18n.revision_content_links`](../database/inventory/table-i18n-revision-content-links.md) | Field-to-original mapping for exact translation reuse. |
| `preparation.preparations` | 007 | [`preparation.preparations`](../database/inventory/table-preparation-preparations.md) | Flexible private container, possibly empty or limited to originals and partial records. |
| `preparation.items` | 007 | [`preparation.items`](../database/inventory/table-preparation-items.md) | Stable item and its working head. An item can precede a typed description. |
| `preparation.item_versions` | 007 | [`preparation.item_versions`](../database/inventory/table-preparation-item-versions.md) | One immutable work version, with a private draft or exact typed revision. |
| `preparation.versions` | 007 | [`preparation.versions`](../database/inventory/table-preparation-versions.md) | One frozen selection in the preparation history. |
| `preparation.members` | 007 | [`preparation.members`](../database/inventory/table-preparation-members.md) | One item version per item included in a frozen preparation version. |
| `preparation.drafts` | 007 | [`preparation.items`](../database/inventory/table-preparation-items.md), [`preparation.item_versions`](../database/inventory/table-preparation-item-versions.md) | The head identifies editable work, including partial drafts. Frozen versions retain separate pins. |
| `preparation.history` | 007 | [`preparation.history`](../database/inventory/table-preparation-history.md) | Attributed workspace events in revision order, without original documents. |
| `preparation.requests` | 007 | [`preparation.requests`](../database/inventory/table-preparation-requests.md) | Immutable request digests and receipts scoped to workspace and actor. |
| `preparation.acquisition_links` | 007 | [`preparation.acquisition_links`](../database/inventory/table-preparation-acquisition-links.md) | Authorized reuse of an original, independent of all other workspaces. |
| `preparation.acquisition_records` | 007 | [`preparation.acquisition_records`](../database/inventory/table-preparation-acquisition-records.md) | Exact original or named extraction used for an observation. |
| `preparation.records` | 007 | [`preparation.records`](../database/inventory/table-preparation-records.md) | Stable producer record identity in a workspace. |
| `preparation.record_versions` | 007 | [`preparation.record_versions`](../database/inventory/table-preparation-record-versions.md) | Observed raw value of one record within one run. |
| `preparation.locators` | 007 | [`preparation.locators`](../database/inventory/table-preparation-locators.md) | A verified byte range and optional typed JSON path in the observed file. |
| `preparation.assertions` | 007 | [`preparation.assertions`](../database/inventory/table-preparation-assertions.md) | One literal claim supported by a precise passage. |
| `preparation.normalized_subjects` | 007 | [`preparation.normalized_subjects`](../database/inventory/table-preparation-normalized-subjects.md) | One normalized subject from a source record. No entity is implied. |
| `preparation.recipes` | 007 | [`preparation.recipes`](../database/inventory/table-preparation-recipes.md) | Stable code for a reusable processing recipe. |
| `preparation.recipe_versions` | 007 | [`preparation.recipe_versions`](../database/inventory/table-preparation-recipe-versions.md) | Frozen parsing, normalization and mapping rules. |
| `preparation.processing_runs` | 007 | [`preparation.processing_runs`](../database/inventory/table-preparation-processing-runs.md) | Attributed execution of a pinned recipe with its exact parameters. |
| `preparation.interpretations` | 007 | [`preparation.interpretations`](../database/inventory/table-preparation-interpretations.md) | An attributed, version-specific reading of a normalized claim. |
| `preparation.proposals` | 007 | [`preparation.proposals`](../database/inventory/table-preparation-proposals.md) | A selectable suggestion from an interpretation or authorized job. |
| `preparation.sync_versions` | 007 | [`preparation.sync_versions`](../database/inventory/table-preparation-sync-versions.md) | Confirmed source input and exact optional key selection. |
| `preparation.sync_entries` | 007 | [`preparation.sync_entries`](../database/inventory/table-preparation-sync-entries.md) | Outcome for one producer key, including missing and rejected observations. |
| `preparation.recovery_origins` | 007 | [`preparation.recovery_origins`](../database/inventory/table-preparation-recovery-origins.md) | Historical item version supplying a selectively restored field. |
| `preparation.recovery_previews` | 007 | [`preparation.recovery_previews`](../database/inventory/table-preparation-recovery-previews.md) | Bounded field-level recovery comparison for one unchanged item head. |
| `cards.value_decisions` | 007 | [`cards.value_decisions`](../database/inventory/table-cards-value-decisions.md) | Field-level choice, including the basis for unchanged or recovered values. |
| `cards.value_evidence` | 007 | [`cards.value_evidence`](../database/inventory/table-cards-value-evidence.md) | Original assertion or selected source item supporting or disputing a choice. |
| `ai.configurations` | 008 | [`ai.configurations`](../database/inventory/table-ai-configurations.md) | Immutable operator-approved model, token bounds and price schedule. No credentials. |
| `ai.settings` | 008 | [`ai.settings`](../database/inventory/table-ai-settings.md) | Single active configuration pointer and dispatch enablement. |
| `ai.archive_job_policy` | 008, 004 | [`ai.settings`](../database/inventory/table-ai-settings.md), [`ai.configurations`](../database/inventory/table-ai-configurations.md), [`sources.acquisitions`](../database/inventory/table-sources-acquisitions.md) | Combine model settings with input consent, job authorization and exact source provenance. |
| `ai.jobs` | 008 | [`ai.jobs`](../database/inventory/table-ai-jobs.md) | One authorized interpretation input, bounded claim and eventual outcome. |
| `ai.budget_periods` | 008 | [`ai.budget_periods`](../database/inventory/table-ai-budget-periods.md) | Global UTC calendar month ledger with separate outstanding and settled amounts. |
| `ai.budget_reservations` | 008 | [`ai.budget_reservations`](../database/inventory/table-ai-budget-reservations.md) | Exactly one worst-case reservation for a dispatched job. |
| `ai.charges` | 008 | [`ai.charges`](../database/inventory/table-ai-charges.md) | At most one known actual charge per reservation, including unusable results. |
| `catalogue.catalogues` | 009 | [`catalogue.catalogues`](../database/inventory/table-catalogue-catalogues.md) | One local editorial boundary, its intake and independent working and public pointers. |
| `catalogue.territories` | 009 | [`catalogue.territories`](../database/inventory/table-catalogue-territories.md) | One exact coverage boundary for a catalogue configuration. |
| `catalogue.language_priorities` | 009 | [`catalogue.language_priorities`](../database/inventory/table-catalogue-language-priorities.md) | One language priority in a pinned configuration. |
| `catalogue.taxonomy_adoptions` | 009 | [`catalogue.taxonomy_adoptions`](../database/inventory/table-catalogue-taxonomy-adoptions.md) | Selected axis release during a half-open date interval for one configuration. |
| `catalogue.shared_entities` | 009 | [`catalogue.shared_entities`](../database/inventory/view-catalogue-shared-entities.md) | A security-barrier view computes the closure from the selected entities and listings. |
| `catalogue.adoptions` | 009 | [`catalogue.adoptions`](../database/inventory/table-catalogue-adoptions.md) | Versioned selection from one preparation into one catalogue. Keep old and rejected choices. |
| `catalogue.adoption_members` | 009 | [`catalogue.adoption_members`](../database/inventory/table-catalogue-adoption-members.md) | One ready member from the selected version, including non-service records. |
| `catalogue.listings` | 009 | [`catalogue.listings`](../database/inventory/table-catalogue-listings.md) | Stable identity for one offer in one catalogue. Autonomous listings outlive their inputs. |
| `catalogue.listing_versions` | 009 | [`catalogue.listing_versions`](../database/inventory/table-catalogue-listing-versions.md) | Immutable service revision selected for one version of a listing. |
| `catalogue.support` | 009 | [`catalogue.support`](../database/inventory/table-catalogue-support.md) | One contributing item version for a listing version. Sources have equal standing. |
| `catalogue.identity_aliases` | 009 | [`catalogue.identity_aliases`](../database/inventory/table-catalogue-identity-aliases.md) | One reviewed link from an earlier listing to its replacement in the same catalogue. |
| `catalogue.offer_assignments` | 009 | [`catalogue.offer_assignments`](../database/inventory/table-catalogue-offer-assignments.md) | Unique current catalogue destination for one source item. |
| `catalogue.match_candidates` | 009 | [`catalogue.match_candidates`](../database/inventory/table-catalogue-match-candidates.md) | Required review of a possible duplicate, missing input, changed source or lost site. |
| `catalogue.resolution_decisions` | 009 | [`catalogue.resolution_decisions`](../database/inventory/table-catalogue-resolution-decisions.md) | Moderator decision on the exact candidate set, kept even after cancellation. |
| `catalogue.resolution_members` | 009 | [`catalogue.resolution_members`](../database/inventory/table-catalogue-resolution-members.md) | One included or removed comparison item at decision time. |
| `catalogue.cases` | 010 | [`catalogue.reports`](../database/inventory/table-catalogue-reports.md), [`catalogue.entries`](../database/inventory/table-catalogue-entries.md) | A report groups entries for support changes, duplicates, sync gaps or a submission. |
| `catalogue.submissions` | 010 | [`catalogue.submissions`](../database/inventory/table-catalogue-submissions.md) | Separately expiring personal data for a receipt. |
| `catalogue.verifications` | 010 | [`catalogue.verifications`](../database/inventory/table-catalogue-verifications.md) | One attributed assessment of a listing version, optionally expiring. |
| `catalogue.review_decisions` | 010, 009 | [`catalogue.decisions`](../database/inventory/table-catalogue-decisions.md), [`catalogue.resolution_decisions`](../database/inventory/table-catalogue-resolution-decisions.md) | Separate report actions from identity resolution decisions. |
| `catalogue.moderation_withdrawals` | 010 | [`catalogue.moderation_withdrawals`](../database/inventory/table-catalogue-moderation-withdrawals.md) | Explicit withdrawal of a version and any separately authorized reinstatement. |
| `catalogue.events` | 009 | [`catalogue.events`](../database/inventory/table-catalogue-events.md) | Attributed decisions in the catalogue, including staging, cancellation and settings. |
| `catalogue.reports` | 010 | [`catalogue.reports`](../database/inventory/table-catalogue-reports.md) | Private receipt and target for one submission, discrepancy or adoption case. |
| `catalogue.entries` | 010 | [`catalogue.entries`](../database/inventory/table-catalogue-entries.md) | One proposed change and its review status. Raw entries never become public fields. |
| `catalogue.inboxes` | 010, 009 | [`catalogue.assignments`](../database/inventory/table-catalogue-assignments.md), [`catalogue.territories`](../database/inventory/table-catalogue-territories.md) | An assignment to a territory identifies the inbox. Null means the general queue. |
| `catalogue.assignments` | 010 | [`catalogue.assignments`](../database/inventory/table-catalogue-assignments.md) | One territorial destination or the general fallback during a routing interval. |
| `catalogue.intake_settings` | 010 | [`catalogue.intake_settings`](../database/inventory/table-catalogue-intake-settings.md) | Explicit enablement of public intake for one catalogue. Defaults to closed. |
| `catalogue.corrections` | 010 | [`catalogue.corrections`](../database/inventory/table-catalogue-corrections.md) | Exact revision saved independently of the associated review decision. |
| `catalogue.decisions` | 010 | [`catalogue.decisions`](../database/inventory/table-catalogue-decisions.md) | Immutable relocation or entry decision with actor, reason and before and after context. |
| `catalogue.deferrals` | 010 | [`catalogue.decisions`](../database/inventory/table-catalogue-decisions.md), [`catalogue.entries`](../database/inventory/table-catalogue-entries.md) | Deferred is a reversible review state with an attributed action. |
| `geo.applications` | 010 | [`geo.position_jobs`](../database/inventory/table-geo-position-jobs.md), [`geo.reviews`](../database/inventory/table-geo-reviews.md) | Each operation targets a concrete version. Its human review establishes the decision. |
| `geo.geocoding_cache` | 010 | [`geo.geocoding_cache`](../database/inventory/table-geo-geocoding-cache.md) | Last approved result for identical scoped coordinates input, method and reference build. |
| `geo.geocoding_results` | 010 | [`geo.observations`](../database/inventory/table-geo-observations.md) | Both manual and automated observations keep the provider and precision. |
| `geo.observations` | 010 | [`geo.observations`](../database/inventory/table-geo-observations.md) | Attributed position result. A recorded observation is not permission to publish. |
| `geo.position_jobs` | 010 | [`geo.position_jobs`](../database/inventory/table-geo-position-jobs.md) | Requested position for a pinned, scoped address and optional site binding. |
| `geo.receipts` | 010 | [`geo.position_jobs`](../database/inventory/table-geo-position-jobs.md), [`geo.observations`](../database/inventory/table-geo-observations.md) | The request and its result identify the exact target and the observation. |
| `geo.reviews` | 010 | [`geo.reviews`](../database/inventory/table-geo-reviews.md) | One human decision on one exact position candidate. |
| `geo.decisions` | 010 | [`geo.reviews`](../database/inventory/table-geo-reviews.md), [`geo.service_coverage`](../database/inventory/table-geo-service-coverage.md) | Separate decisions on a proposed point from service eligibility. |
| `geo.service_coverage` | 010 | [`geo.service_coverage`](../database/inventory/table-geo-service-coverage.md) | Reviewed geographic eligibility, independent of physical site location. |
| `geo.service_memberships` | 010, 011 | [`geo.service_coverage`](../database/inventory/table-geo-service-coverage.md), [`catalogue.release_coverage`](../database/inventory/table-catalogue-release-coverage.md) | A release pins one eligibility decision at a concrete boundary version. |
| `geo.site_corrections` | 010, 006 | [`geo.observations`](../database/inventory/table-geo-observations.md), [`geo.reviews`](../database/inventory/table-geo-reviews.md), [`cards.service_at_location`](../database/inventory/table-cards-service-at-location.md) | Position changes require an observation and review. Address or binding changes require a new revision. |
| `catalogue.releases` | 011 | [`catalogue.releases`](../database/inventory/table-catalogue-releases.md) | Immutable release candidate and its precise working and policy preconditions. |
| `catalogue.release_entries` | 011 | [`catalogue.release_entries`](../database/inventory/table-catalogue-release-entries.md) | One public candidate service version per catalogue identity. |
| `catalogue.release_inputs` | 011 | [`catalogue.release_inputs`](../database/inventory/table-catalogue-release-inputs.md) | One adopted preparation and exact selection per release. |
| `catalogue.release_dependencies` | 011 | [`catalogue.release_dependencies`](../database/inventory/table-catalogue-release-dependencies.md) | Closed set of selected immutable revisions, including providers, hosts and locations. |
| `catalogue.release_approvals` | 011 | [`catalogue.release_approvals`](../database/inventory/table-catalogue-release-approvals.md) | Explicit approval or refusal. Only the latest decision can authorize activation. |
| `catalogue.activations` | 011 | [`catalogue.activations`](../database/inventory/table-catalogue-activations.md) | Atomic public selection. Each release can be activated only once. |
| `catalogue.public_changes` | 011 | [`catalogue.public_changes`](../database/inventory/table-catalogue-public-changes.md) | One committed cache invalidation for publication, withdrawal, intake or privacy. |
| `catalogue.read_versions` | 009, 010, 011 | [`catalogue.catalogues`](../database/inventory/table-catalogue-catalogues.md), [`catalogue.public_state`](../database/inventory/table-catalogue-public-state.md), [`catalogue.public_changes`](../database/inventory/table-catalogue-public-changes.md) | Generate snapshot tokens from scoped versions and current policy. Track global invalidation separately. |
| `api.export_manifests` | deferred | — | Deferred. A bounded export reads the exact authorized snapshot. No managed distribution lifecycle was requested. |

## Additional tables

| Installed table | Change | Responsibility |
| --- | --- | --- |
| [`access.restore_gate`](../database/inventory/table-access-restore-gate.md) | 002 | Recovery interlock. Absence means a new installation. A closed gate denies normal callers. |
| [`access.scopes`](../database/inventory/table-access-scopes.md) | 002 | Registered authorization boundaries. A UUID alone never grants access. |
| [`ai.events`](../database/inventory/table-ai-events.md) | 008 | Attributed lifecycle and configuration transitions without original text. |
| [`ai.requests`](../database/inventory/table-ai-requests.md) | 008 | Retry key for a request or explicitly reused eligible job. |
| [`cards.calendar_versions`](../database/inventory/table-cards-calendar-versions.md) | 006 | One complete approved calendar publication. |
| [`cards.costs`](../database/inventory/table-cards-costs.md) | 006 | One structured cost fact and optional monetary amount. |
| [`cards.directions`](../database/inventory/table-cards-directions.md) | 006 | One instruction on how to reach or use the service. |
| [`cards.organization_links`](../database/inventory/table-cards-organization-links.md) | 006 | Ordered provider, host or other organization association. |
| [`catalogue.active_targets`](../database/inventory/table-catalogue-active-targets.md) | 010 | Current release targets used to validate incoming listing reports. |
| [`catalogue.configurations`](../database/inventory/table-catalogue-configurations.md) | 009 | Territory, language and vocabulary selection authored at one point in time. |
| [`catalogue.exclusions`](../database/inventory/table-catalogue-exclusions.md) | 009 | Explicit withdrawal prevents an import from restoring an offer without review. |
| [`catalogue.public_state`](../database/inventory/table-catalogue-public-state.md) | 010 | Global cache generation. The empty installation has an implicit generation of zero. |
| [`catalogue.release_aliases`](../database/inventory/table-catalogue-release-aliases.md) | 011 | Historical identifier resolved to a listing selected in this exact release. |
| [`catalogue.release_coverage`](../database/inventory/table-catalogue-release-coverage.md) | 011 | Selected eligibility decision for the release and exact boundary. |
| [`catalogue.release_positions`](../database/inventory/table-catalogue-release-positions.md) | 011 | Reviewed address position per selected site binding. |
| [`catalogue.release_translations`](../database/inventory/table-catalogue-release-translations.md) | 011 | Exact published translation per selected original and target language. |
| [`preparation.edition_members`](../database/inventory/table-preparation-edition-members.md) | 007 | A parsed acquisition and exact index run within a delivery. |
| [`preparation.editions`](../database/inventory/table-preparation-editions.md) | 007 | Complete receipt for a verified ordered delivery in one preparation. |
| [`preparation.subject_links`](../database/inventory/table-preparation-subject-links.md) | 007 | Attributed source link, separation or removal of a link between two service items. |
| [`preparation.sync_plans`](../database/inventory/table-preparation-sync-plans.md) | 007 | Time-limited importer comparison bound to the current workspace revision. |
| [`sources.restore_attempts`](../database/inventory/table-sources-restore-attempts.md) | 013 | One-use lease authorizing controlled recovery of a previously exported backup. |
| [`catalogue.visitor_receipts`](../database/inventory/table-catalogue-visitor-receipts.md) | 016 | Private status credentials and parent-child resolution. |
| [`catalogue.visitor_settings`](../database/inventory/table-catalogue-visitor-settings.md) | 016 | Catalogue limits and unique reserved origin. |
| [`sources.visitor_uploads`](../database/inventory/table-sources-visitor-uploads.md) | 016 | Scope untrusted uploads separately from admitted acquisitions. |
| [`catalogue.prepared_reports`](../database/inventory/view-catalogue-prepared-reports.md) | 018 | Resolve the private working item through the attributed preparation decision without a second copy of the receipt. |
