# sources.registry

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

Registered source metadata, separate from publication consent and private documents.

**table** · internal · `004_sources`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Originals follow scoped retention and suppression rules. Backups and live uses fence deletion.

Treat receipts, paths, original bytes and independent registry data as private. Check the exact source grant.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `source_id` | `uuid` | no | gen_random_uuid() | Registered origin of the material. |
| `request_key` | `uuid` | no |  | Caller-assigned retry identifier within the actor and target. |
| `created_by` | `uuid` | no |  | Creating actor. The first invitation is issued by the administrator before an actor exists. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `name` | `text` | no |  | Display name preserved as entered. |
| `source_kind` | `text` | no |  | Origin classification supplied at registration. |
| `publisher` | `text` | yes |  | Named producer when known. |
| `homepage` | `text` | yes |  | Optional informational URL. The database never fetches it. |
| `license` | `text` | yes |  | Known usage terms. Null conveys no permission. |
| `attribution` | `text` | yes |  | Requested source credit when supplied. |

## Keys and rules

- `registry_attribution_check` · `CHECK ((length(attribution) <= 4000))`
- `registry_created_by_fkey` · `FOREIGN KEY (created_by) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `registry_created_by_request_key_key` · `UNIQUE (created_by, request_key)`
- `registry_homepage_check` · `CHECK ((length(homepage) <= 2048))`
- `registry_license_check` · `CHECK ((length(license) <= 2000))`
- `registry_name_check` · `CHECK ((access.has_text(name) AND (length(name) <= 200)))`
- `registry_pkey` · `PRIMARY KEY (source_id)`
- `registry_publisher_check` · `CHECK ((length(publisher) <= 500))`
- `registry_source_kind_check` · `CHECK ((access.has_text(source_kind) AND (length(source_kind) <= 80)))`
- `registry_created_by_request_key_key` · `CREATE UNIQUE INDEX registry_created_by_request_key_key ON sources.registry USING btree (created_by, request_key)`
- `registry_pkey` · `CREATE UNIQUE INDEX registry_pkey ON sources.registry USING btree (source_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON sources.registry FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.source_admit(uuid,text)`](routine-api-source-admit-a884a58ac2.md), [`routine:api.source_list()`](routine-api-source-list-ae47ed6e9e.md), [`routine:api.source_register(uuid,jsonb)`](routine-api-source-register-03b4777eb6.md)
- Write · [`routine:api.source_register(uuid,jsonb)`](routine-api-source-register-03b4777eb6.md)

## Connections

- Target of mentions (inferred) · [`routine:api.source_register(uuid,jsonb)`](routine-api-source-register-03b4777eb6.md)
- Target of reads (inferred) · [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.source_admit(uuid,text)`](routine-api-source-admit-a884a58ac2.md), [`routine:api.source_list()`](routine-api-source-list-ae47ed6e9e.md), [`routine:api.source_register(uuid,jsonb)`](routine-api-source-register-03b4777eb6.md), [`routine:catalogue.assert_releasable(catalogue.releases,uuid)`](routine-catalogue-assert-releasable-52dbd4fb25.md), [`routine:catalogue.attribution(jsonb,uuid)`](routine-catalogue-attribution-7deb47a5ae.md)
- Target of references (catalogue) · [`constraint:access.automation_policies.automated_origin`](table-access-automation-policies.md), [`constraint:access.source_admissions.admitted_origin`](table-access-source-admissions.md), [`constraint:catalogue.adoptions.adoptions_source_id_fkey`](table-catalogue-adoptions.md), [`constraint:preparation.editions.editions_source_id_fkey`](table-preparation-editions.md), [`constraint:preparation.items.items_source_id_fkey`](table-preparation-items.md), [`constraint:preparation.records.records_source_id_fkey`](table-preparation-records.md), [`constraint:preparation.sync_plans.sync_plans_source_id_fkey`](table-preparation-sync-plans.md), [`constraint:preparation.sync_versions.sync_versions_source_id_fkey`](table-preparation-sync-versions.md), [`constraint:sources.contents.contents_source_id_fkey`](table-sources-contents.md), [`constraint:sources.intents.intents_source_id_fkey`](table-sources-intents.md), [`constraint:sources.resources.resources_source_id_fkey`](table-sources-resources.md), [`constraint:taxonomy.source_mappings.source_mappings_source_id_fkey`](table-taxonomy-source-mappings.md)
- Target of writes (inferred) · [`routine:api.source_register(uuid,jsonb)`](routine-api-source-register-03b4777eb6.md)
