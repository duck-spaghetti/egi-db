# catalogue.adoptions

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Versioned selection from one preparation into one catalogue. Keep old and rejected choices.

**table** · internal · `009_catalogue`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `adoption_id` | `uuid` | no | gen_random_uuid() | Immutable identity of a particular version and subset selection. |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `version_id` | `uuid` | no |  | Exact frozen selection of item versions within a workspace. |
| `prior` | `uuid` | yes |  | Previously applied adoption for this pair, absent on first selection. |
| `detached` | `boolean` | no | false | True for an explicit empty replacement retaining the prior version reference. |
| `status` | `text` | no |  | Selection state. One applied selection and at most one candidate per pair. |
| `revision` | `bigint` | no |  | Working catalogue counter captured at staging. |
| `token` | `uuid` | no | gen_random_uuid() | Comparison token rotated after every decision. |
| `request_key` | `uuid` | no |  | Caller-assigned retry identifier within the actor and target. |
| `request_digest` | `text` | no |  | Canonical input digest checked against a retried request. |
| `actor_id` | `uuid` | no |  | Human or registered service actor responsible for this action. |
| `source_id` | `uuid` | yes |  | Source authorized to automate, absent for ordinary manual work. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `applied_at` | `timestamp with time zone` | yes |  | Successful selection time, absent while pending or cancelled. |

## Keys and rules

- `adoptions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `adoptions_adoption_id_preparation_id_version_id_key` · `UNIQUE (adoption_id, preparation_id, version_id)`
- `adoptions_catalogue_id_actor_id_request_key_key` · `UNIQUE (catalogue_id, actor_id, request_key)`
- `adoptions_catalogue_id_fkey` · `FOREIGN KEY (catalogue_id) REFERENCES catalogue.catalogues(catalogue_id)`
  - 0..many children to 1 parent · [`table:catalogue.catalogues`](table-catalogue-catalogues.md)
- `adoptions_catalogue_id_preparation_id_adoption_id_key` · `UNIQUE (catalogue_id, preparation_id, adoption_id)`
- `adoptions_catalogue_id_preparation_id_prior_fkey` · `FOREIGN KEY (catalogue_id, preparation_id, prior) REFERENCES catalogue.adoptions(catalogue_id, preparation_id, adoption_id)`
  - 0..many children to 0..1 parent · [`table:catalogue.adoptions`](table-catalogue-adoptions.md)
- `adoptions_pkey` · `PRIMARY KEY (adoption_id)`
- `adoptions_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES preparation.preparations(preparation_id)`
  - 0..many children to 1 parent · [`table:preparation.preparations`](table-preparation-preparations.md)
- `adoptions_preparation_id_version_id_fkey` · `FOREIGN KEY (preparation_id, version_id) REFERENCES preparation.versions(preparation_id, version_id)`
  - 0..many children to 1 parent · [`table:preparation.versions`](table-preparation-versions.md)
- `adoptions_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)`
  - 0..many children to 0..1 parent · [`table:sources.registry`](table-sources-registry.md)
- `adoptions_status_check` · `CHECK ((status = ANY (ARRAY['pending'::text, 'applied'::text, 'superseded'::text, 'cancelled'::text])))`
- `adoptions_adoption_id_preparation_id_version_id_key` · `CREATE UNIQUE INDEX adoptions_adoption_id_preparation_id_version_id_key ON catalogue.adoptions USING btree (adoption_id, preparation_id, version_id)`
- `adoptions_catalogue_id_actor_id_request_key_key` · `CREATE UNIQUE INDEX adoptions_catalogue_id_actor_id_request_key_key ON catalogue.adoptions USING btree (catalogue_id, actor_id, request_key)`
- `adoptions_catalogue_id_preparation_id_adoption_id_key` · `CREATE UNIQUE INDEX adoptions_catalogue_id_preparation_id_adoption_id_key ON catalogue.adoptions USING btree (catalogue_id, preparation_id, adoption_id)`
- `adoptions_pkey` · `CREATE UNIQUE INDEX adoptions_pkey ON catalogue.adoptions USING btree (adoption_id)`
- `one_adoption` · `CREATE UNIQUE INDEX one_adoption ON catalogue.adoptions USING btree (catalogue_id, preparation_id) WHERE (status = 'applied'::text)`
- `one_candidate` · `CREATE UNIQUE INDEX one_candidate ON catalogue.adoptions USING btree (catalogue_id, preparation_id) WHERE (status = 'pending'::text)`
- `settle_adoption` · `CREATE TRIGGER settle_adoption AFTER UPDATE OF status ON catalogue.adoptions FOR EACH ROW EXECUTE FUNCTION catalogue.settle_comparison()`
  - [`routine:catalogue.settle_comparison()`](routine-catalogue-settle-comparison-ed6f224118.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_preview(uuid,uuid,integer,integer)`](routine-api-adoption-preview-504089cf2f.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.catalogue_check(jsonb)`](routine-api-catalogue-check-5a86184c54.md), [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_history(uuid,bigint,integer)`](routine-api-catalogue-history-2a620576be.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_overview(uuid)`](routine-api-catalogue-overview-487dbca362.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_snapshot(uuid,text,uuid,uuid,uuid,text,timestamp with time zone,uuid)`](routine-api-catalogue-snapshot-7483e7b875.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.contributions(uuid,uuid,uuid,integer,integer)`](routine-api-contributions-d596488500.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md), [`routine:api.withdrawal_status(uuid,uuid,text[])`](routine-api-withdrawal-status-af1901b63f.md)
- Write · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md)

## Connections

- Target of mentions (inferred) · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_preview(uuid,uuid,integer,integer)`](routine-api-adoption-preview-504089cf2f.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:catalogue.check_selection(catalogue.releases,uuid)`](routine-catalogue-check-selection-3214e4f231.md), [`routine:catalogue.pending(uuid,uuid,uuid,uuid,boolean)`](routine-catalogue-pending-2d9ce4e06e.md), [`routine:catalogue.signal_candidate()`](routine-catalogue-signal-candidate-13e8db23bc.md)
- Target of reads (catalogue) · [`view:catalogue.shared_entities`](view-catalogue-shared-entities.md)
- Target of reads (inferred) · [`routine:api.adoption_preview(uuid,uuid,integer,integer)`](routine-api-adoption-preview-504089cf2f.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.catalogue_history(uuid,bigint,integer)`](routine-api-catalogue-history-2a620576be.md), [`routine:api.catalogue_overview(uuid)`](routine-api-catalogue-overview-487dbca362.md), [`routine:api.contributions(uuid,uuid,uuid,integer,integer)`](routine-api-contributions-d596488500.md), [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md), [`routine:catalogue."position"(jsonb,uuid,uuid,uuid,uuid,uuid)`](routine-catalogue-position-acc0ec283d.md), [`routine:catalogue.check_machine(catalogue.adoptions,uuid,text)`](routine-catalogue-check-machine-cee818641b.md), [`routine:catalogue.check_selection(catalogue.releases,uuid)`](routine-catalogue-check-selection-3214e4f231.md), [`routine:catalogue.compare(uuid,jsonb)`](routine-catalogue-compare-01ee8a08ae.md), [`routine:catalogue.input_access(uuid,uuid,boolean,uuid,boolean)`](routine-catalogue-input-access-77fa60682c.md), [`routine:catalogue.intake_guard()`](routine-catalogue-intake-guard-792cc804c7.md), [`routine:catalogue.pending(uuid,uuid,uuid,uuid,boolean)`](routine-catalogue-pending-2d9ce4e06e.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md), [`routine:catalogue.proposed(uuid)`](routine-catalogue-proposed-039e4d4933.md), [`routine:catalogue.signal_candidate()`](routine-catalogue-signal-candidate-13e8db23bc.md)
- Target of references (catalogue) · [`constraint:catalogue.adoption_members.adoption_members_adoption_id_preparation_id_version_id_fkey`](table-catalogue-adoption-members.md), [`constraint:catalogue.adoptions.adoptions_catalogue_id_preparation_id_prior_fkey`](table-catalogue-adoptions.md), [`constraint:catalogue.match_candidates.match_candidates_adoption_id_fkey`](table-catalogue-match-candidates.md), [`constraint:catalogue.release_inputs.release_inputs_catalogue_id_preparation_id_adoption_id_fkey`](table-catalogue-release-inputs.md), [`constraint:catalogue.resolution_decisions.resolution_decisions_adoption_id_fkey`](table-catalogue-resolution-decisions.md)
- Target of writes (inferred) · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_cancel(uuid,uuid,uuid,text)`](routine-api-adoption-cancel-269379db83.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.catalogue_create(uuid,text,text,uuid[])`](routine-api-catalogue-create-1805723796.md)
