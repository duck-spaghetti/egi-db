# sources.uses

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

Retention claim by a consumer or operator, with explicit release.

**table** · internal · `004_sources`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Originals follow scoped retention and suppression rules. Backups and live uses fence deletion.

Treat receipts, paths, original bytes and independent registry data as private. Check the exact source grant.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `use_id` | `bigint` | no | identity always | Individual claim on a retained original. |
| `acquisition_id` | `uuid` | no |  | Exact observation of an original, independent of byte identity. |
| `kind` | `text` | no |  | Discriminator constrained to the supported kinds in this domain. |
| `reference` | `text` | no |  | Consumer reference or hold identifier. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `released_at` | `timestamp with time zone` | yes |  | Time a use ended. Null while active. |
| `released_by` | `uuid` | yes |  | Actor ending this use. Null while active. |

## Keys and rules

- `uses_acquisition_id_fkey` · `FOREIGN KEY (acquisition_id) REFERENCES sources.acquisitions(acquisition_id)`
  - 0..many children to 1 parent · [`table:sources.acquisitions`](table-sources-acquisitions.md)
- `uses_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `uses_check` · `CHECK (((released_by IS NULL) = (released_at IS NULL)))`
- `uses_kind_check` · `CHECK ((kind = ANY (ARRAY['citation'::text, 'decision'::text, 'conflict'::text, 'derivation'::text, 'publication'::text, 'operation'::text, 'hold'::text, 'membership'::text])))`
- `uses_pkey` · `PRIMARY KEY (use_id)`
- `uses_reference_check` · `CHECK (access.has_text(reference))`
- `uses_released_by_fkey` · `FOREIGN KEY (released_by) REFERENCES access.actors(actor_id)`
  - 0..many children to 0..1 parent · [`table:access.actors`](table-access-actors.md)
- `one_active_use` · `CREATE UNIQUE INDEX one_active_use ON sources.uses USING btree (acquisition_id, kind, reference) WHERE (released_at IS NULL)`
- `uses_pkey` · `CREATE UNIQUE INDEX uses_pkey ON sources.uses USING btree (use_id)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.retention_plan()`](routine-api-retention-plan-23caf2afc4.md)
- Write · [`routine:api.evidence_use(uuid,uuid,text,text,boolean)`](routine-api-evidence-use-91f65bcf9e.md), [`routine:api.preparation_link(uuid,uuid,bigint,uuid)`](routine-api-preparation-link-af6eb61a1a.md)

## Connections

- Target of owned by (catalogue) · [`sequence:sources.uses_use_id_seq`](sequence-sources-uses-use-id-seq.md)
- Target of reads (inferred) · [`routine:api.retention_plan()`](routine-api-retention-plan-23caf2afc4.md)
- Target of writes (inferred) · [`routine:api.evidence_use(uuid,uuid,text,text,boolean)`](routine-api-evidence-use-91f65bcf9e.md), [`routine:api.preparation_link(uuid,uuid,bigint,uuid)`](routine-api-preparation-link-af6eb61a1a.md)
