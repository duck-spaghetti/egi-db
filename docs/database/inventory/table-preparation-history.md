# preparation.history

[Home](../../README.md) · [Domain](../../domains/preparation.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-preparation.md)

Attributed workspace events in revision order, without original documents.

**table** · internal · `007_preparation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep frozen members and their evidence while referenced. Recovery creates new work.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `event_id` | `bigint` | no | identity always | Local sequence for ordering. Gaps are allowed. |
| `preparation_id` | `uuid` | no |  | Private workspace identity. No cross-workspace rights are implied. |
| `revision` | `bigint` | no |  | Monotone workspace revision guarding confirmation. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `action` | `text` | no |  | Recorded operation on the subject. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `details` | `jsonb` | no |  | Additional event facts. Never store credentials. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `history_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `history_pkey` · `PRIMARY KEY (event_id)`
- `history_preparation_id_fkey` · `FOREIGN KEY (preparation_id) REFERENCES preparation.preparations(preparation_id)`
  - 0..many children to 1 parent · [`table:preparation.preparations`](table-preparation-preparations.md)
- `history_preparation_id_revision_key` · `UNIQUE (preparation_id, revision)`
- `history_reason_check` · `CHECK (access.has_text(reason))`
- `history_pkey` · `CREATE UNIQUE INDEX history_pkey ON preparation.history USING btree (event_id)`
- `history_preparation_id_revision_key` · `CREATE UNIQUE INDEX history_preparation_id_revision_key ON preparation.history USING btree (preparation_id, revision)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON preparation.history FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of owned by (catalogue) · [`sequence:preparation.history_event_id_seq`](sequence-preparation-history-event-id-seq.md)
- Target of reads (inferred) · [`routine:api.activity(timestamp with time zone,integer,integer)`](routine-api-activity-5662a8bfe1.md), [`routine:api.preparation_history(uuid,uuid,integer,integer)`](routine-api-preparation-history-32fbdcbc17.md)
- Target of writes (inferred) · [`routine:preparation.create_private(uuid,uuid,text,timestamp with time zone,uuid)`](routine-preparation-create-private-fa32fec6b3.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md)
