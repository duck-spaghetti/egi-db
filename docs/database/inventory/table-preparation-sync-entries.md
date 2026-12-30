# preparation.sync_entries

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Outcome for one producer key, including missing and rejected observations.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep frozen members and their evidence while referenced. Recovery creates new work.

Private editorial work. Release only the reviewed projection. Evidence access requires its own grants.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `sync_version` | `uuid` | no |  | Confirmed source batch, including individual refusal outcomes. |
| `item_key` | `text` | no |  | Stable record key in this workspace. Preserve case and leading zeroes. |
| `item_version` | `uuid` | yes |  | Immutable exact version of a source item. |
| `status` | `text` | no |  | Current lifecycle state. |
| `failure` | `text` | yes |  | Safe SQLSTATE or discrepancy code. Null for success. |

## Keys and rules

- `sync_entries_item_version_fkey` · `FOREIGN KEY (item_version) REFERENCES preparation.item_versions(item_version)`
  - 0..many children to 0..1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `sync_entries_pkey` · `PRIMARY KEY (sync_version, item_key)`
- `sync_entries_status_check` · `CHECK ((status = ANY (ARRAY['applied'::text, 'unchanged'::text, 'missing'::text, 'conflict'::text, 'rejected'::text, 'skipped'::text])))`
- `sync_entries_sync_version_fkey` · `FOREIGN KEY (sync_version) REFERENCES preparation.sync_versions(sync_version)`
  - 0..many children to 1 parent · [`table:preparation.sync_versions`](table-preparation-sync-versions.md)
- `sync_entries_pkey` · `CREATE UNIQUE INDEX sync_entries_pkey ON preparation.sync_entries USING btree (sync_version, item_key)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON preparation.sync_entries FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)
- `sync_discrepancy` · `CREATE TRIGGER sync_discrepancy AFTER INSERT ON preparation.sync_entries FOR EACH ROW WHEN ((new.status = ANY (ARRAY['missing'::text, 'conflict'::text, 'rejected'::text]))) EXECUTE FUNCTION catalogue.signal_gap()`
  - [`routine:catalogue.signal_gap()`](routine-catalogue-signal-gap-af1d18cdfd.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md), [`routine:api.sync_history(uuid,uuid,integer)`](routine-api-sync-history-e4446ca785.md)
- Write · [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md)

## Connections

- Target of reads (inferred) · [`routine:catalogue.check_machine(catalogue.adoptions,uuid,text)`](routine-catalogue-check-machine-cee818641b.md), [`routine:catalogue.trace_release(uuid,boolean)`](routine-catalogue-trace-release-e34d6ca1b3.md), [`routine:preparation.sync_result(uuid)`](routine-preparation-sync-result-5f8948742d.md)
- Target of writes (inferred) · [`routine:api.sync_confirm(uuid,uuid,text[])`](routine-api-sync-confirm-ab0de2733c.md)
