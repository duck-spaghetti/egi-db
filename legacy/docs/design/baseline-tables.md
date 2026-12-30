# Candidate tables by responsibility

**M2.4 · planning inventory.** [Installation proposal](baseline-plan.md) ·
[Current object to target mapping](schema-matrix.csv) · [Count method](schema-transition.md#what-changes).
Each row lists relations within one schema. The three-digit number is the
first proposed change for this group. Cross-domain constraints and commands
can follow later. These are storage candidates, not a public SQL surface.

| Change | Schema | Candidate relations | Constraint or decision to check |
| --- | --- | --- | --- |
| 002 | access | `actors`, `identities`, `accounts`, `sessions`, `request_actors`, `invitations` | Bind verified identity, purpose and transaction. Expired and revoked sessions fail closed. |
| 002 | access | `grants`, `automation_policies`, `visibility_policies`, `source_admissions`, `events` | Check capability, target, policy version and actor. Bind domain targets once providers exist. |
| 002 | access | `contact_protections`, `contact_protection_scopes`, `contact_protection_resolutions` | Check current restrictions even for historical reads. |
| 003 | transports | `versions`, `patterns`, `trips`, `departures` | [Exact-version keys and atomic loading](transports-plan.md#storage-proposal). |
| 004 | sources | `registry`, `resources`, `acquisitions`, `extractions` | A receipt pins an observation. Equal bytes can have independent histories. |
| 004 | sources | `contents`, `storage_locations`, `uses`, `suppressions` | Separate byte identity within a sharing domain from use and access. |
| 004 | sources | `intents`, `flow_intents`, `cm_aliases` | Compare storage retries with workflow retries before combining. Retain recovery aliases until restore proves them unnecessary. |
| 004 | sources | `backup_sets`, `backup_contents`, `registry_events`, `registry_fences`, `restore_gate` | Pin backup membership and deny reopening before revocations are checked. |
| 005 | geo | `territories`, `territory_revisions`, `address_datasets`, `address_builds`, `active_address_builds`, `streets`, `civic_numbers`, `civic_positions` | One active reference build per dataset. Keep historical reference matches reproducible. |
| 005 | taxonomy | `vocabularies`, `vocabulary_revisions`, `axes`, `terms`, `term_revisions`, `broader_links`, `releases`, `release_axes`, `release_terms`, `source_mappings` | Pin memberships and mapping version. Detect hierarchy cycles. |
| 005 | i18n | `languages`, `content_units`, `translations`, `translation_heads`, `translation_reviews`, `translation_publications`, `translation_update_requests` | Tie translations to precise text versions. Preserve source fallback. |
| 006 | cards | `entities`, `entity_revisions`, `organizations`, `organization_revisions`, `locations`, `location_revisions`, `services`, `service_revisions` | Enforce a single matching subtype. Reuse shared keys only where they simplify typed references. |
| 006 | cards | `components`, `revision_extensions`, `revision_territories`, `offering_facts`, `access_conditions`, `service_languages` | Prefer typed fields for stable facts. Check actual extension contents before removing any representation. |
| 006 | cards | `addresses`, `contact_entries`, `service_contact_links`, `location_organizations`, `service_organizations`, `service_at_location`, `site_details` | Bind exact revisions. Distinguish provider, host, per-site overrides and explicit clears. |
| 006 | cards | `schedules`, `schedule_days`, `schedule_intervals`, `schedule_calendar_links`, `schedule_exception_effects`, `exception_calendars`, `exception_intervals`, `calendar_event_versions` | Validate interval boundaries and freeze calendar dependencies. |
| 006 | taxonomy | `assignments` | Bind the entity revision and the applicable vocabulary release. |
| 006 | i18n | `revision_content_links` | Bind text by field and revision. |
| 007 | preparation | `preparations`, `items`, `item_versions`, `versions`, `members`, `drafts`, `history`, `requests` | One version per item in a frozen selection. Retain receipt, actor and ordinal for replay. |
| 007 | preparation | `acquisition_links`, `acquisition_records`, `records`, `record_versions`, `locators`, `assertions`, `normalized_subjects` | Many-to-many authorized inputs. Each documentary assertion reaches an exact record and location. |
| 007 | preparation | `recipes`, `recipe_versions`, `processing_runs`, `interpretations`, `proposals` | Freeze rules and mappings per run. Separate interpretation from the editorial choice. |
| 007 | preparation | `sync_versions`, `sync_entries`, `recovery_origins`, `recovery_previews` | Preserve confirmed source sets and same-item recovery. Exclude parent unions. |
| 007 | cards | `value_decisions`, `value_evidence` | Connect versioned assertions to choices. Allow an authored correction without a fabricated source. |
| 008 | ai | `configurations`, `settings`, `archive_job_policy`, `jobs`, `budget_periods`, `budget_reservations`, `charges` | Compare configuration scopes. Lease jobs against exact authorized inputs. Account for retries once. |
| 009 | catalogue | `catalogues`, `territories`, `language_priorities`, `taxonomy_adoptions`, `shared_entities` | Keep geography optional and decisions local. Prevent overlapping active adoptions per axis. |
| 009 | catalogue | `adoptions`, `adoption_members`, `listings`, `listing_versions`, `support`, `identity_aliases` | One current adoption per pair. Require membership in the pinned preparation version. Preserve all supporting identities. |
| 009 | catalogue | `offer_assignments`, `match_candidates`, `resolution_decisions`, `resolution_members` | Prevent concurrent double assignment. Retain negative decisions and the evidence they cover. |
| 010 | catalogue | `cases`, `submissions`, `verifications`, `review_decisions`, `moderation_withdrawals`, `events` | Distinguish verification, decision and exclusion from later publication. |
| 010 | catalogue | `reports`, `entries`, `inboxes`, `assignments`, `intake_settings`, `corrections`, `decisions`, `deferrals` | Unique intake receipt. One report can reach several inboxes. Defer and resume without applying a correction. |
| 010 | geo | `applications`, `geocoding_cache`, `geocoding_results`, `observations`, `position_jobs`, `receipts`, `reviews`, `decisions`, `service_coverage`, `service_memberships`, `site_corrections` | Separate candidate, reviewed point and eligibility. Reject stale results after site changes. |
| 011 | catalogue | `releases`, `release_entries`, `release_inputs`, `release_dependencies`, `release_approvals`, `activations`, `public_changes`, `read_versions` | Pin adopted subsets and complete dependency closure. Switch atomically. Separate public invalidation from preview freshness. |
| deferred | api | `export_manifests` | Reserved in M2.3. Defer storage until an export lifecycle requires it. Check existing obligations before approval. |

This accounts for 168 M2.3 candidates and four transport relations.
Deferring one reserved table leaves **171 potential tables** in the first
build. This estimate assumes no further splits or consolidations. `hsds`
uses read-only projections. None of the counts measures performance.
