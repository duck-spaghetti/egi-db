# catalogue.catalogues

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

One local editorial boundary, its intake and independent working and public pointers.

**table** · internal · `009_catalogue`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `slug` | `text` | no |  | Stable human-readable key unique across catalogues. |
| `title` | `text` | no |  | Human-readable workspace title. |
| `created_by` | `uuid` | no |  | Creating actor. The first invitation is issued by the administrator before an actor exists. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `request_key` | `uuid` | no |  | Caller-assigned retry identifier within the actor and target. |
| `request_digest` | `text` | no |  | Canonical input digest checked against a retried request. |
| `intake_id` | `uuid` | no |  | Protected private preparation for reports about new services. |
| `configuration_id` | `uuid` | no |  | Exact immutable model and cost configuration. |
| `revision` | `bigint` | no | 0 | Monotone workspace revision guarding confirmation. |
| `public_sequence` | `bigint` | no | 0 | Monotonic catalogue cache generation, including late restrictions. |
| `policy_version` | `bigint` | no | 0 | Local policy counter for consumer cache keys. |
| `active_release` | `uuid` | yes |  | Currently visible immutable release, null before the first activation. |
| `enabled` | `boolean` | no | true | Whether the binding is effective. |

## Keys and rules

- `active_selection` · `FOREIGN KEY (catalogue_id, active_release) REFERENCES catalogue.releases(catalogue_id, release_id)`
  - 0..1 children to 0..1 parent · [`table:catalogue.releases`](table-catalogue-releases.md)
- `catalogues_created_by_fkey` · `FOREIGN KEY (created_by) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `catalogues_created_by_request_key_key` · `UNIQUE (created_by, request_key)`
- `catalogues_intake_id_fkey` · `FOREIGN KEY (intake_id) REFERENCES preparation.preparations(preparation_id)`
  - 0..1 children to 1 parent · [`table:preparation.preparations`](table-preparation-preparations.md)
- `catalogues_intake_id_key` · `UNIQUE (intake_id)`
- `catalogues_pkey` · `PRIMARY KEY (catalogue_id)`
- `catalogues_slug_check` · `CHECK ((slug ~ '^[a-z0-9][a-z0-9_-]{0,99}$'::text))`
- `catalogues_slug_key` · `UNIQUE (slug)`
- `catalogues_title_check` · `CHECK ((access.has_text(title) AND (length(title) <= 200)))`
- `selected_configuration` · `FOREIGN KEY (catalogue_id, configuration_id) REFERENCES catalogue.configurations(catalogue_id, configuration_id) DEFERRABLE INITIALLY DEFERRED`
  - 0..1 children to 1 parent · [`table:catalogue.configurations`](table-catalogue-configurations.md)
- `catalogues_created_by_request_key_key` · `CREATE UNIQUE INDEX catalogues_created_by_request_key_key ON catalogue.catalogues USING btree (created_by, request_key)`
- `catalogues_intake_id_key` · `CREATE UNIQUE INDEX catalogues_intake_id_key ON catalogue.catalogues USING btree (intake_id)`
- `catalogues_pkey` · `CREATE UNIQUE INDEX catalogues_pkey ON catalogue.catalogues USING btree (catalogue_id)`
- `catalogues_slug_key` · `CREATE UNIQUE INDEX catalogues_slug_key ON catalogue.catalogues USING btree (slug)`
- `fence_policy` · `CREATE TRIGGER fence_policy AFTER UPDATE OF policy_version ON catalogue.catalogues FOR EACH ROW WHEN ((new.policy_version <> old.policy_version)) EXECUTE FUNCTION sources.policy_loss()`
  - [`routine:sources.policy_loss()`](routine-sources-policy-loss-807f430815.md)
- `public_change` · `CREATE TRIGGER public_change AFTER UPDATE OF public_sequence ON catalogue.catalogues FOR EACH ROW WHEN ((new.public_sequence <> old.public_sequence)) EXECUTE FUNCTION catalogue.track_public_change()`
  - [`routine:catalogue.track_public_change()`](routine-catalogue-track-public-change-ab503b2c17.md)

## Connections

- Target of mentions (inferred) · [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.catalogue_snapshot(uuid,text,uuid,uuid,uuid,text,timestamp with time zone,uuid)`](routine-api-catalogue-snapshot-7483e7b875.md), [`routine:api.public_sequence(uuid)`](routine-api-public-sequence-4cb6fbbaf2.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md)
- Target of reads (inferred) · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_preview(uuid,uuid,integer,integer)`](routine-api-adoption-preview-504089cf2f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.catalogue_overview(uuid)`](routine-api-catalogue-overview-487dbca362.md), [`routine:api.catalogue_settings(uuid,bigint,text[],jsonb,uuid[],text)`](routine-api-catalogue-settings-717dbf8f9b.md), [`routine:api.catalogue_snapshot(uuid,text,uuid,uuid,uuid,text,timestamp with time zone,uuid)`](routine-api-catalogue-snapshot-7483e7b875.md), [`routine:api.catalogues(boolean)`](routine-api-catalogues-e00ed06cc9.md), [`routine:api.contact_protect(uuid,uuid,uuid,uuid,bigint,text)`](routine-api-contact-protect-b80f4e4d2d.md), [`routine:api.contact_resolve(uuid,uuid,bigint,text)`](routine-api-contact-resolve-5df165da48.md), [`routine:api.intake_setting(uuid,boolean,text)`](routine-api-intake-setting-55225c5d63.md), [`routine:api.operations_queue(integer,integer)`](routine-api-operations-queue-6e448111b1.md), [`routine:api.public_sequence(uuid)`](routine-api-public-sequence-4cb6fbbaf2.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)`](routine-api-report-action-3a848db00f.md), [`routine:api.report_submit(uuid,uuid,text,jsonb,uuid,uuid,double precision,double precision,jsonb)`](routine-api-report-submit-e416ef1e5a.md), [`routine:api.service_area(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-service-area-dbe6e8dde1.md), [`routine:api.visibility_set(uuid,text,uuid,boolean,bigint,text)`](routine-api-visibility-set-2d9d6ad222.md), [`routine:api.withdrawal_status(uuid,uuid,text[])`](routine-api-withdrawal-status-af1901b63f.md), [`routine:catalogue.assert_releasable(catalogue.releases,uuid)`](routine-catalogue-assert-releasable-52dbd4fb25.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.automated(uuid,uuid,uuid,text)`](routine-catalogue-automated-5e424dc598.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md), [`routine:catalogue.pending(uuid,uuid,uuid,uuid,boolean)`](routine-catalogue-pending-2d9ce4e06e.md), [`routine:catalogue.route(catalogue.reports)`](routine-catalogue-route-dbf2a1f2be.md), [`routine:catalogue.translation_changed()`](routine-catalogue-translation-changed-3dca99ff82.md), [`routine:sources.registry_policy()`](routine-sources-registry-policy-6a0d384119.md)
- Target of references (catalogue) · [`constraint:access.automation_policies.automation_catalogue`](table-access-automation-policies.md), [`constraint:access.contact_protections.protection_catalogue`](table-access-contact-protections.md), [`constraint:access.visibility_policies.visibility_catalogue`](table-access-visibility-policies.md), [`constraint:catalogue.adoptions.adoptions_catalogue_id_fkey`](table-catalogue-adoptions.md), [`constraint:catalogue.configurations.configurations_catalogue_id_fkey`](table-catalogue-configurations.md), [`constraint:catalogue.events.events_catalogue_id_fkey`](table-catalogue-events.md), [`constraint:catalogue.intake_settings.intake_settings_catalogue_id_fkey`](table-catalogue-intake-settings.md), [`constraint:catalogue.listings.listings_catalogue_id_fkey`](table-catalogue-listings.md), [`constraint:catalogue.public_changes.public_changes_catalogue_id_fkey`](table-catalogue-public-changes.md), [`constraint:catalogue.releases.releases_catalogue_id_fkey`](table-catalogue-releases.md), [`constraint:catalogue.reports.reports_catalogue_id_fkey`](table-catalogue-reports.md), [`constraint:i18n.translations.translation_catalogue`](table-i18n-translations.md), [`constraint:preparation.preparations.protected_intake`](table-preparation-preparations.md)
- Target of writes (inferred) · [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.catalogue_settings(uuid,bigint,text[],jsonb,uuid[],text)`](routine-api-catalogue-settings-717dbf8f9b.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:catalogue.invalidate(uuid,boolean)`](routine-catalogue-invalidate-e61877c9b3.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md)
