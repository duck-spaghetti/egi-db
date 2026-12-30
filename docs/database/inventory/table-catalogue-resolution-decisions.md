# catalogue.resolution_decisions

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Moderator decision on the exact candidate set, kept even after cancellation.

**table** · internal · `009_catalogue`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `decision_id` | `uuid` | no | gen_random_uuid() | Attributed resolution of one group of matches or changes. |
| `adoption_id` | `uuid` | no |  | Immutable identity of a particular version and subset selection. |
| `action` | `text` | no |  | Review outcome for a candidate group, such as a match, distinction, retention or withdrawal. |
| `listing_id` | `uuid` | yes |  | Future identity, not yet installed. Distinct pairs do not have one. |
| `revision_id` | `uuid` | yes |  | Optional staged replacement. Distinct and withdrawal choices have none. |
| `actor_id` | `uuid` | no |  | Human or registered service actor responsible for this action. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `resolution_decisions_action_check` · `CHECK ((action = ANY (ARRAY['distinct'::text, 'same'::text, 'revise'::text, 'retain'::text, 'withdraw'::text])))`
- `resolution_decisions_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `resolution_decisions_adoption_id_fkey` · `FOREIGN KEY (adoption_id) REFERENCES catalogue.adoptions(adoption_id)`
  - 0..many children to 1 parent · [`table:catalogue.adoptions`](table-catalogue-adoptions.md)
- `resolution_decisions_check` · `CHECK (((action = 'distinct'::text) = (listing_id IS NULL)))`
- `resolution_decisions_check1` · `CHECK (((action = ANY (ARRAY['distinct'::text, 'withdraw'::text])) = (revision_id IS NULL)))`
- `resolution_decisions_pkey` · `PRIMARY KEY (decision_id)`
- `resolution_decisions_reason_check` · `CHECK (access.has_text(reason))`
- `resolution_decisions_revision_id_fkey` · `FOREIGN KEY (revision_id) REFERENCES cards.service_revisions(revision_id)`
  - 0..many children to 0..1 parent · [`table:cards.service_revisions`](table-cards-service-revisions.md)
- `resolution_decisions_pkey` · `CREATE UNIQUE INDEX resolution_decisions_pkey ON catalogue.resolution_decisions USING btree (decision_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON catalogue.resolution_decisions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_preview(uuid,uuid,integer,integer)`](routine-api-adoption-preview-504089cf2f.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md)
- Write · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md)

## Connections

- Target of reads (inferred) · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md), [`routine:catalogue.check_machine(catalogue.adoptions,uuid,text)`](routine-catalogue-check-machine-cee818641b.md), [`routine:catalogue.check_selection(catalogue.releases,uuid)`](routine-catalogue-check-selection-3214e4f231.md), [`routine:catalogue.compare(uuid,jsonb)`](routine-catalogue-compare-01ee8a08ae.md), [`routine:catalogue.field_history(uuid[],boolean)`](routine-catalogue-field-history-cbb9144550.md), [`routine:catalogue.review_inputs(catalogue.adoptions,uuid,boolean,jsonb)`](routine-catalogue-review-inputs-1dcc34280d.md)
- Target of references (catalogue) · [`constraint:catalogue.match_candidates.match_candidates_decision_id_fkey`](table-catalogue-match-candidates.md), [`constraint:catalogue.resolution_members.resolution_members_decision_id_fkey`](table-catalogue-resolution-members.md)
- Target of writes (inferred) · [`routine:api.adoption_resolve(uuid,uuid,uuid,text,uuid[],jsonb,jsonb,text,uuid,uuid[])`](routine-api-adoption-resolve-96eec7062f.md)
