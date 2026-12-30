# catalogue.activations

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Atomic public selection. Each release can be activated only once.

**table** · internal · `011_publication`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `activation_id` | `uuid` | no | gen_random_uuid() | Immutable publication fact tying the public change to a reviewed selection. |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `release_id` | `uuid` | no |  | Immutable vocabulary edition. |
| `approval_id` | `uuid` | no |  | Attributed decision required to publish an exact release. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `public_sequence` | `bigint` | no |  | Monotonic catalogue cache generation, including late restrictions. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `activations_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `activations_approval_id_fkey` · `FOREIGN KEY (approval_id) REFERENCES catalogue.release_approvals(approval_id)`
  - 0..many children to 1 parent · [`table:catalogue.release_approvals`](table-catalogue-release-approvals.md)
- `activations_catalogue_id_public_sequence_key` · `UNIQUE (catalogue_id, public_sequence)`
- `activations_catalogue_id_release_id_fkey` · `FOREIGN KEY (catalogue_id, release_id) REFERENCES catalogue.releases(catalogue_id, release_id)`
  - 0..1 children to 1 parent · [`table:catalogue.releases`](table-catalogue-releases.md)
- `activations_pkey` · `PRIMARY KEY (activation_id)`
- `activations_reason_check` · `CHECK (access.has_text(reason))`
- `activations_release_id_key` · `UNIQUE (release_id)`
- `activations_catalogue_id_public_sequence_key` · `CREATE UNIQUE INDEX activations_catalogue_id_public_sequence_key ON catalogue.activations USING btree (catalogue_id, public_sequence)`
- `activations_pkey` · `CREATE UNIQUE INDEX activations_pkey ON catalogue.activations USING btree (activation_id)`
- `activations_release_id_key` · `CREATE UNIQUE INDEX activations_release_id_key ON catalogue.activations USING btree (release_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON catalogue.activations FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of reads (inferred) · [`routine:api.catalogue_snapshot(uuid,text,uuid,uuid,uuid,text,timestamp with time zone,uuid)`](routine-api-catalogue-snapshot-7483e7b875.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_history(uuid,integer,integer)`](routine-api-release-history-613f1bfd06.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md)
- Target of writes (inferred) · [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md)
