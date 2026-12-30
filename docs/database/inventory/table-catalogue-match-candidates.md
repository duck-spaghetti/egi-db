# catalogue.match_candidates

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Required review of a possible duplicate, missing input, changed source or lost site.

**table** · internal · `009_catalogue`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `candidate_id` | `uuid` | no | gen_random_uuid() | Review case identifier within a pending comparison. |
| `adoption_id` | `uuid` | no |  | Immutable identity of a particular version and subset selection. |
| `kind` | `text` | no |  | Duplicate item pair, editorial identity match, changed support, missing input or disputed site loss. |
| `left_item` | `uuid` | no |  | First stable preparation item in the comparison. |
| `left_version` | `uuid` | no |  | Exact item version on the first side. |
| `right_item` | `uuid` | yes |  | Second item when comparing two offers, otherwise absent. |
| `right_version` | `uuid` | yes |  | Exact item version on the optional second side. |
| `listing_id` | `uuid` | yes |  | Current listing for an editorial comparison, change or loss. Null for an item pair. |
| `target_version` | `uuid` | yes |  | Exact editorial listing version compared with the left item. Null for item comparisons and support changes. |
| `fingerprint` | `text` | no |  | Comparison digest over exact input pins. |
| `basis` | `text` | no |  | Trigger such as a matching name, lost site or reported pair. |
| `decision_id` | `uuid` | yes |  | Applied reasoning for this comparison, absent until reviewed. |

## Keys and rules

- `match_candidates_adoption_id_fingerprint_key` · `UNIQUE (adoption_id, fingerprint)`
- `match_candidates_adoption_id_fkey` · `FOREIGN KEY (adoption_id) REFERENCES catalogue.adoptions(adoption_id)`
  - 0..many children to 1 parent · [`table:catalogue.adoptions`](table-catalogue-adoptions.md)
- `match_candidates_check` · `CHECK (((kind = 'identity'::text) = (target_version IS NOT NULL)))`
- `match_candidates_check1` · `CHECK (((kind <> 'identity'::text) OR (listing_id IS NOT NULL)))`
- `match_candidates_check2` · `CHECK (((right_item IS NULL) = (right_version IS NULL)))`
- `match_candidates_check3` · `CHECK (((kind = 'duplicate'::text) = (right_item IS NOT NULL)))`
- `match_candidates_check4` · `CHECK (((right_item IS NULL) OR (left_item < right_item)))`
- `match_candidates_decision_id_fkey` · `FOREIGN KEY (decision_id) REFERENCES catalogue.resolution_decisions(decision_id)`
  - 0..many children to 0..1 parent · [`table:catalogue.resolution_decisions`](table-catalogue-resolution-decisions.md)
- `match_candidates_kind_check` · `CHECK ((kind = ANY (ARRAY['duplicate'::text, 'identity'::text, 'changed'::text, 'missing'::text, 'disputed'::text])))`
- `match_candidates_left_item_fkey` · `FOREIGN KEY (left_item) REFERENCES preparation.items(item_id)`
  - 0..many children to 1 parent · [`table:preparation.items`](table-preparation-items.md)
- `match_candidates_left_version_fkey` · `FOREIGN KEY (left_version) REFERENCES preparation.item_versions(item_version)`
  - 0..many children to 1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `match_candidates_listing_id_fkey` · `FOREIGN KEY (listing_id) REFERENCES catalogue.listings(listing_id)`
  - 0..many children to 0..1 parent · [`table:catalogue.listings`](table-catalogue-listings.md)
- `match_candidates_listing_id_target_version_fkey` · `FOREIGN KEY (listing_id, target_version) REFERENCES catalogue.listing_versions(listing_id, listing_version)`
  - 0..many children to 0..1 parent · [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md)
- `match_candidates_pkey` · `PRIMARY KEY (candidate_id)`
- `match_candidates_right_item_fkey` · `FOREIGN KEY (right_item) REFERENCES preparation.items(item_id)`
  - 0..many children to 0..1 parent · [`table:preparation.items`](table-preparation-items.md)
- `match_candidates_right_version_fkey` · `FOREIGN KEY (right_version) REFERENCES preparation.item_versions(item_version)`
  - 0..many children to 0..1 parent · [`table:preparation.item_versions`](table-preparation-item-versions.md)
- `decision_comparisons` · `CREATE INDEX decision_comparisons ON catalogue.match_candidates USING btree (fingerprint, decision_id)`
- `match_candidates_adoption_id_fingerprint_key` · `CREATE UNIQUE INDEX match_candidates_adoption_id_fingerprint_key ON catalogue.match_candidates USING btree (adoption_id, fingerprint)`
- `match_candidates_pkey` · `CREATE UNIQUE INDEX match_candidates_pkey ON catalogue.match_candidates USING btree (candidate_id)`
- `new_comparison` · `CREATE TRIGGER new_comparison AFTER INSERT ON catalogue.match_candidates FOR EACH ROW EXECUTE FUNCTION catalogue.signal_candidate()`
  - [`routine:catalogue.signal_candidate()`](routine-catalogue-signal-candidate-13e8db23bc.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_preview(uuid,uuid,integer,integer)`](routine-api-adoption-preview-504089cf2f.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md), [`routine:api.catalogue_overview(uuid)`](routine-api-catalogue-overview-487dbca362.md)
- Write · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md)

## Connections

- Target of reads (inferred) · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_preview(uuid,uuid,integer,integer)`](routine-api-adoption-preview-504089cf2f.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:catalogue.compare(uuid,jsonb)`](routine-catalogue-compare-01ee8a08ae.md), [`routine:catalogue.connected(uuid,uuid[],uuid[])`](routine-catalogue-connected-baabea3d5f.md), [`routine:catalogue.review_inputs(catalogue.adoptions,uuid,boolean,jsonb)`](routine-catalogue-review-inputs-1dcc34280d.md), [`routine:catalogue.settle_comparison()`](routine-catalogue-settle-comparison-ed6f224118.md), [`routine:catalogue.stage_result(catalogue.adoptions)`](routine-catalogue-stage-result-b4619e3647.md)
- Target of references (catalogue) · [`constraint:catalogue.reports.reports_candidate_id_fkey`](table-catalogue-reports.md)
- Target of writes (inferred) · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:catalogue.compare(uuid,jsonb)`](routine-catalogue-compare-01ee8a08ae.md)
