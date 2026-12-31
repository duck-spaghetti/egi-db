# preparation.sync_versions

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Confirmed source input and exact optional key selection.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `sync_version` | `uuid` | no | gen_random_uuid() | Confirmed source batch, including individual refusal outcomes. |
| `token` | `uuid` | no |  | Random single-plan identifier bound to the authenticated actor and observed workspace revision. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `source_id` | `uuid` | no |  | Registered origin of the material. |
| `revision` | `bigint` | no |  | Monotone workspace revision guarding confirmation. |
| `actor_id` | `uuid` | no |  | Human or registered service actor responsible for this action. |
| `selection` | `text[]` | yes |  | Producer keys selected for confirmation. Null includes the full plan. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `sync_versions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `sync_versions_pkey` · `PRIMARY KEY (sync_version)`
- `sync_versions_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES preparation.preparations(preparation_id)`
  - 0..many children to 1 parent · [`table:preparation.preparations`](table-preparation-preparations.md)
- `sync_versions_preparation_id_revision_key` · `UNIQUE (preparation_id, revision)`
- `sync_versions_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)`
  - 0..many children to 1 parent · [`table:sources.registry`](table-sources-registry.md)
- `sync_versions_token_fkey` · `FOREIGN KEY (token) REFERENCES preparation.sync_plans(token)`
  - 0..1 children to 1 parent · [`table:preparation.sync_plans`](table-preparation-sync-plans.md)
- `sync_versions_token_key` · `UNIQUE (token)`
- `sync_versions_pkey` · `CREATE UNIQUE INDEX sync_versions_pkey ON preparation.sync_versions USING btree (sync_version)`
- `sync_versions_preparation_id_revision_key` · `CREATE UNIQUE INDEX sync_versions_preparation_id_revision_key ON preparation.sync_versions USING btree (preparation_id, revision)`
- `sync_versions_token_key` · `CREATE UNIQUE INDEX sync_versions_token_key ON preparation.sync_versions USING btree (token)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON preparation.sync_versions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.sync_history(uuid,uuid,integer)`](routine-api-sync-history-e4446ca785.md)
- Write · [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md)

## Connections

- Target of mentions (inferred) · [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:catalogue.signal_gap()`](routine-catalogue-signal-gap-af1d18cdfd.md)
- Target of reads (inferred) · [`routine:api.report_detail(uuid,uuid,boolean)`](routine-api-report-detail-2db2ad9457.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.sync_history(uuid,uuid,integer)`](routine-api-sync-history-e4446ca785.md), [`routine:catalogue.check_machine(catalogue.adoptions,uuid,text)`](routine-catalogue-check-machine-cee818641b.md), [`routine:catalogue.signal_gap()`](routine-catalogue-signal-gap-af1d18cdfd.md), [`routine:catalogue.trace_release(uuid,boolean)`](routine-catalogue-trace-release-e34d6ca1b3.md), [`routine:preparation.sync_result(uuid)`](routine-preparation-sync-result-5f8948742d.md)
- Target of references (catalogue) · [`constraint:catalogue.reports.reports_sync_version_fkey`](table-catalogue-reports.md), [`constraint:preparation.sync_entries.sync_entries_sync_version_fkey`](table-preparation-sync-entries.md)
- Target of writes (inferred) · [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md)
