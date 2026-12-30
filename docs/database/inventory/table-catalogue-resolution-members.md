# catalogue.resolution_members

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

One included or removed comparison item at decision time.

**table** · internal · `009_catalogue`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `decision_id` | `uuid` | no |  | Resolution that reviewed this input and its prior assignment. |
| `item_id` | `uuid` | no |  | Stable identity of the related preparation item. |
| `item_version` | `uuid` | no |  | Immutable exact version of a source item. |
| `active` | `boolean` | no |  | False for an input that the proposed selection removes. |
| `previous_listing` | `uuid` | yes |  | Existing working assignment, absent for a new offer. |

## Keys and rules

- `resolution_members_decision_id_fkey` · `FOREIGN KEY (decision_id) REFERENCES catalogue.resolution_decisions(decision_id)`
  - 0..many children to 1 parent · [`table:catalogue.resolution_decisions`](table-catalogue-resolution-decisions.md)
- `resolution_members_item_id_fkey` · `FOREIGN KEY (item_id) REFERENCES preparation.items(item_id)`
  - 0..many children to 1 parent · [`table:preparation.items`](table-preparation-items.md)
- `resolution_members_item_version_fkey` · `FOREIGN KEY (item_version) REFERENCES preparation.item_versions(item_version)`
  - 0..many children to 1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `resolution_members_pkey` · `PRIMARY KEY (decision_id, item_id)`
- `resolution_members_previous_listing_fkey` · `FOREIGN KEY (previous_listing) REFERENCES catalogue.listings(listing_id)`
  - 0..many children to 0..1 parent · [`table:catalogue.listings`](table-catalogue-listings.md)
- `resolution_members_pkey` · `CREATE UNIQUE INDEX resolution_members_pkey ON catalogue.resolution_members USING btree (decision_id, item_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON catalogue.resolution_members FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_preview(uuid,uuid,integer,integer)`](routine-api-adoption-preview-504089cf2f.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md)
- Write · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md)

## Connections

- Target of reads (inferred) · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:catalogue.field_history(uuid[],boolean)`](routine-catalogue-field-history-cbb9144550.md), [`routine:catalogue.review_inputs(catalogue.adoptions,uuid,boolean,jsonb)`](routine-catalogue-review-inputs-1dcc34280d.md)
- Target of writes (inferred) · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md)
