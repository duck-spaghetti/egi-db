# access.actors

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

One human or service principal. A machine login must match both its name and its original role OID.

**table** · internal · `002_access`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Protect credentials and identities. Retain decision history separately from expired request state.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `actor_id` | `uuid` | no | gen_random_uuid() | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `database_role` | `name` | yes |  | Service login name. Null for humans. |
| `role_oid` | `oid` | yes |  | Original PostgreSQL login identifier. Recreating the name cannot restore authority. |
| `display_name` | `text` | no |  | Human-readable attribution label. |
| `enabled` | `boolean` | no | true | Whether the binding is effective. |

## Keys and rules

- `actors_check` · `CHECK (((database_role IS NULL) = (role_oid IS NULL)))`
- `actors_database_role_key` · `UNIQUE (database_role)`
- `actors_display_name_check` · `CHECK (access.has_text(display_name))`
- `actors_pkey` · `PRIMARY KEY (actor_id)`
- `actors_role_oid_key` · `UNIQUE (role_oid)`
- `actors_database_role_key` · `CREATE UNIQUE INDEX actors_database_role_key ON access.actors USING btree (database_role)`
- `actors_pkey` · `CREATE UNIQUE INDEX actors_pkey ON access.actors USING btree (actor_id)`
- `actors_role_oid_key` · `CREATE UNIQUE INDEX actors_role_oid_key ON access.actors USING btree (role_oid)`
- `record_disable` · `CREATE TRIGGER record_disable AFTER UPDATE OF enabled ON access.actors FOR EACH ROW WHEN ((old.enabled AND (NOT new.enabled))) EXECUTE FUNCTION sources.record_revocation()`
  - [`routine:sources.record_revocation()`](routine-sources-record-revocation-4e97501501.md)

## Connections

- Target of reads (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:api.list_accounts()`](routine-api-list-accounts-bdafcdf52a.md), [`routine:api.read_invitation(text)`](routine-api-read-invitation-f4ce07fa32.md), [`routine:api.set_grants(text,uuid,uuid,text[])`](routine-api-set-grants-d36334733a.md), [`routine:api.verify_session(text,text,uuid,uuid)`](routine-api-verify-session-75b24ba8f7.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:sources.registry_snapshot()`](routine-sources-registry-snapshot-c66898badb.md)
- Target of references (catalogue) · [`constraint:access.accounts.accounts_actor_id_fkey`](table-access-accounts.md), [`constraint:access.accounts.accounts_created_by_fkey`](table-access-accounts.md), [`constraint:access.automation_policies.automation_policies_actor_id_fkey`](table-access-automation-policies.md), [`constraint:access.automation_policies.automation_policies_approved_by_fkey`](table-access-automation-policies.md), [`constraint:access.contact_protection_resolutions.contact_protection_resolutions_actor_id_fkey`](table-access-contact-protection-resolutions.md), [`constraint:access.contact_protections.contact_protections_actor_id_fkey`](table-access-contact-protections.md), [`constraint:access.events.events_actor_id_fkey`](table-access-events.md), [`constraint:access.grants.grants_actor_id_fkey`](table-access-grants.md), [`constraint:access.grants.grants_granted_by_fkey`](table-access-grants.md), [`constraint:access.invitations.invitations_created_by_fkey`](table-access-invitations.md), [`constraint:access.request_actors.request_actors_actor_id_fkey`](table-access-request-actors.md), [`constraint:access.scopes.scopes_created_by_fkey`](table-access-scopes.md), [`constraint:access.source_admissions.source_admissions_actor_id_fkey`](table-access-source-admissions.md), [`constraint:access.visibility_policies.visibility_policies_actor_id_fkey`](table-access-visibility-policies.md), [`constraint:cards.calendar_versions.calendar_versions_actor_id_fkey`](table-cards-calendar-versions.md), [`constraint:cards.entities.entities_created_by_fkey`](table-cards-entities.md), [`constraint:cards.entity_revisions.entity_revisions_actor_id_fkey`](table-cards-entity-revisions.md), [`constraint:cards.value_decisions.value_decisions_actor_id_fkey`](table-cards-value-decisions.md), [`constraint:geo.territory_revisions.territory_revisions_actor_id_fkey`](table-geo-territory-revisions.md), [`constraint:i18n.languages.languages_actor_id_fkey`](table-i18n-languages.md), [`constraint:i18n.translation_publications.translation_publications_actor_id_fkey`](table-i18n-translation-publications.md), [`constraint:i18n.translation_reviews.translation_reviews_actor_id_fkey`](table-i18n-translation-reviews.md), [`constraint:i18n.translations.translations_actor_id_fkey`](table-i18n-translations.md), [`constraint:preparation.acquisition_links.acquisition_links_actor_id_fkey`](table-preparation-acquisition-links.md), [`constraint:preparation.assertions.assertions_actor_id_fkey`](table-preparation-assertions.md), [`constraint:preparation.editions.editions_actor_id_fkey`](table-preparation-editions.md), [`constraint:preparation.history.history_actor_id_fkey`](table-preparation-history.md), [`constraint:preparation.interpretations.interpretations_actor_id_fkey`](table-preparation-interpretations.md), [`constraint:preparation.item_versions.item_versions_actor_id_fkey`](table-preparation-item-versions.md), [`constraint:preparation.preparations.preparations_created_by_fkey`](table-preparation-preparations.md), [`constraint:preparation.processing_runs.processing_runs_actor_id_fkey`](table-preparation-processing-runs.md), [`constraint:preparation.proposals.proposals_actor_id_fkey`](table-preparation-proposals.md), [`constraint:preparation.recipe_versions.recipe_versions_actor_id_fkey`](table-preparation-recipe-versions.md), [`constraint:preparation.recovery_previews.recovery_previews_actor_id_fkey`](table-preparation-recovery-previews.md), [`constraint:preparation.requests.requests_actor_id_fkey`](table-preparation-requests.md), [`constraint:preparation.subject_links.subject_links_actor_id_fkey`](table-preparation-subject-links.md), [`constraint:preparation.sync_plans.sync_plans_actor_id_fkey`](table-preparation-sync-plans.md), [`constraint:preparation.sync_versions.sync_versions_actor_id_fkey`](table-preparation-sync-versions.md), [`constraint:preparation.versions.versions_actor_id_fkey`](table-preparation-versions.md), [`constraint:sources.backup_sets.backup_sets_created_by_fkey`](table-sources-backup-sets.md), [`constraint:sources.intents.intents_actor_id_fkey`](table-sources-intents.md), [`constraint:sources.registry.registry_created_by_fkey`](table-sources-registry.md), [`constraint:sources.registry_fences.registry_fences_actor_id_fkey`](table-sources-registry-fences.md), [`constraint:sources.suppressions.suppressions_actor_id_fkey`](table-sources-suppressions.md), [`constraint:sources.uses.uses_actor_id_fkey`](table-sources-uses.md), [`constraint:sources.uses.uses_released_by_fkey`](table-sources-uses.md), [`constraint:taxonomy.releases.releases_actor_id_fkey`](table-taxonomy-releases.md), [`constraint:transports.versions.versions_loaded_by_fkey`](table-transports-versions.md)
- Target of writes (inferred) · [`routine:access.create_person(text,text,text,text,uuid)`](routine-access-create-person-f52701bf29.md), [`routine:access.register_machine(name,text)`](routine-access-register-machine-9d71708590.md), [`routine:api.deactivate_account(uuid)`](routine-api-deactivate-account-1908033d3f.md)
