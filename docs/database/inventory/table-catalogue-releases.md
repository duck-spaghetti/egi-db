# catalogue.releases

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Immutable release candidate and its precise working and policy preconditions.

**table** · internal · `011_publication`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `release_id` | `uuid` | no | gen_random_uuid() | Immutable identity of this catalogue snapshot. Visibility requires an activation. |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `configuration_id` | `uuid` | no |  | Frozen catalogue configuration used by all readers of the release. |
| `previous` | `uuid` | yes |  | Expected active release when frozen. Null for the first publication. |
| `restored_from` | `uuid` | yes |  | Earlier activated release copied verbatim, absent for a working freeze. |
| `revision` | `bigint` | no |  | Catalogue revision at freeze, including the current revision when restoring. |
| `policy_version` | `bigint` | no |  | Local policy counter for consumer cache keys. |
| `actor_id` | `uuid` | no |  | Human or registered service actor responsible for this action. |
| `request_key` | `uuid` | no |  | Caller-assigned retry identifier within the actor and target. |
| `request_digest` | `text` | no |  | Canonical input digest checked against a retried request. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `releases_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `releases_catalogue_id_actor_id_request_key_key` · `UNIQUE (catalogue_id, actor_id, request_key)`
- `releases_catalogue_id_configuration_id_fkey` · `FOREIGN KEY (catalogue_id, configuration_id) REFERENCES catalogue.configurations(catalogue_id, configuration_id)`
  - 0..many children to 1 parent · [`table:catalogue.configurations`](table-catalogue-configurations.md)
- `releases_catalogue_id_fkey` · `FOREIGN KEY (catalogue_id) REFERENCES catalogue.catalogues(catalogue_id)`
  - 0..many children to 1 parent · [`table:catalogue.catalogues`](table-catalogue-catalogues.md)
- `releases_catalogue_id_previous_fkey` · `FOREIGN KEY (catalogue_id, previous) REFERENCES catalogue.releases(catalogue_id, release_id)`
  - 0..many children to 0..1 parent · [`table:catalogue.releases`](table-catalogue-releases.md)
- `releases_catalogue_id_release_id_key` · `UNIQUE (catalogue_id, release_id)`
- `releases_catalogue_id_restored_from_fkey` · `FOREIGN KEY (catalogue_id, restored_from) REFERENCES catalogue.releases(catalogue_id, release_id)`
  - 0..many children to 0..1 parent · [`table:catalogue.releases`](table-catalogue-releases.md)
- `releases_pkey` · `PRIMARY KEY (release_id)`
- `releases_reason_check` · `CHECK (access.has_text(reason))`
- `releases_catalogue_id_actor_id_request_key_key` · `CREATE UNIQUE INDEX releases_catalogue_id_actor_id_request_key_key ON catalogue.releases USING btree (catalogue_id, actor_id, request_key)`
- `releases_catalogue_id_release_id_key` · `CREATE UNIQUE INDEX releases_catalogue_id_release_id_key ON catalogue.releases USING btree (catalogue_id, release_id)`
- `releases_pkey` · `CREATE UNIQUE INDEX releases_pkey ON catalogue.releases USING btree (release_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON catalogue.releases FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.catalogue_check(jsonb)`](routine-api-catalogue-check-5a86184c54.md), [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_snapshot(uuid,text,uuid,uuid,uuid,text,timestamp with time zone,uuid)`](routine-api-catalogue-snapshot-7483e7b875.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.catalogues(boolean)`](routine-api-catalogues-e00ed06cc9.md), [`routine:api.contributions(uuid,uuid,uuid,integer,integer)`](routine-api-contributions-d596488500.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_compare(uuid,uuid,uuid,integer,integer)`](routine-api-release-compare-227ea46adf.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_history(uuid,integer,integer)`](routine-api-release-history-613f1bfd06.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.visibility_set(uuid,text,uuid,boolean,bigint,text)`](routine-api-visibility-set-2d9d6ad222.md)
- Write · [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md)

## Connections

- Target of mentions (inferred) · [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md)
- Target of reads (inferred) · [`routine:api.catalogue_snapshot(uuid,text,uuid,uuid,uuid,text,timestamp with time zone,uuid)`](routine-api-catalogue-snapshot-7483e7b875.md), [`routine:api.catalogues(boolean)`](routine-api-catalogues-e00ed06cc9.md), [`routine:api.contributions(uuid,uuid,uuid,integer,integer)`](routine-api-contributions-d596488500.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_compare(uuid,uuid,uuid,integer,integer)`](routine-api-release-compare-227ea46adf.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_history(uuid,integer,integer)`](routine-api-release-history-613f1bfd06.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.visibility_set(uuid,text,uuid,boolean,bigint,text)`](routine-api-visibility-set-2d9d6ad222.md), [`routine:catalogue.trace_release(uuid,boolean)`](routine-catalogue-trace-release-e34d6ca1b3.md)
- Target of references (catalogue) · [`constraint:catalogue.activations.activations_catalogue_id_release_id_fkey`](table-catalogue-activations.md), [`constraint:catalogue.catalogues.active_selection`](table-catalogue-catalogues.md), [`constraint:catalogue.public_changes.public_changes_active_release_fkey`](table-catalogue-public-changes.md), [`constraint:catalogue.release_approvals.release_approvals_release_id_fkey`](table-catalogue-release-approvals.md), [`constraint:catalogue.release_dependencies.release_dependencies_release_id_fkey`](table-catalogue-release-dependencies.md), [`constraint:catalogue.release_entries.release_entries_catalogue_id_release_id_fkey`](table-catalogue-release-entries.md), [`constraint:catalogue.release_inputs.release_inputs_catalogue_id_release_id_fkey`](table-catalogue-release-inputs.md), [`constraint:catalogue.release_translations.release_translations_catalogue_id_release_id_fkey`](table-catalogue-release-translations.md), [`constraint:catalogue.releases.releases_catalogue_id_previous_fkey`](table-catalogue-releases.md), [`constraint:catalogue.releases.releases_catalogue_id_restored_from_fkey`](table-catalogue-releases.md)
- Target of writes (inferred) · [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md)
