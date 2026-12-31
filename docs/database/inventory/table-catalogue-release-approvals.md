# catalogue.release_approvals

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Explicit approval or refusal. Only the latest decision can authorize activation.

**table** · internal · `011_publication`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `approval_id` | `uuid` | no | gen_random_uuid() | Attributed decision required to publish an exact release. |
| `release_id` | `uuid` | no |  | Exact catalogue release to which this selection or decision belongs. |
| `actor_id` | `uuid` | no |  | Human or registered service actor responsible for this action. |
| `approved` | `boolean` | no |  | Whether the candidate passed this review. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `sequence` | `bigint` | no | identity always | Server-assigned ordering independent of the wall clock. |

## Keys and rules

- `release_approvals_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `release_approvals_pkey` · `PRIMARY KEY (approval_id)`
- `release_approvals_reason_check` · `CHECK (access.has_text(reason))`
- `release_approvals_release_id_fkey` · `FOREIGN KEY (release_id) REFERENCES catalogue.releases(release_id)`
  - 0..many children to 1 parent · [`table:catalogue.releases`](table-catalogue-releases.md)
- `release_approvals_sequence_key` · `UNIQUE (sequence)`
- `release_approvals_pkey` · `CREATE UNIQUE INDEX release_approvals_pkey ON catalogue.release_approvals USING btree (approval_id)`
- `release_approvals_sequence_key` · `CREATE UNIQUE INDEX release_approvals_sequence_key ON catalogue.release_approvals USING btree (sequence)`
- `release_review` · `CREATE INDEX release_review ON catalogue.release_approvals USING btree (release_id, sequence DESC)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON catalogue.release_approvals FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_history(uuid,integer,integer)`](routine-api-release-history-613f1bfd06.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md)
- Write · [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md)

## Connections

- Target of mentions (inferred) · [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md)
- Target of owned by (catalogue) · [`sequence:catalogue.release_approvals_sequence_seq`](sequence-catalogue-release-approvals-sequence-seq.md)
- Target of reads (inferred) · [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_history(uuid,integer,integer)`](routine-api-release-history-613f1bfd06.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md)
- Target of references (catalogue) · [`constraint:catalogue.activations.activations_approval_id_fkey`](table-catalogue-activations.md)
- Target of writes (inferred) · [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md)
