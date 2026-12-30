# catalogue.events

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-catalogue.md)

Attributed decisions in the catalogue, including staging, cancellation and settings.

**table** · internal · `009_catalogue`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `event_id` | `bigint` | no | identity always | Local sequence for ordering. Gaps are allowed. |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `action` | `text` | no |  | Recorded operation on the subject. |
| `revision` | `bigint` | no |  | Catalogue revision when recorded, shared by pending events. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `details` | `jsonb` | no |  | Additional event facts. Never store credentials. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `events_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `events_catalogue_id_fkey` · `FOREIGN KEY (catalogue_id) REFERENCES catalogue.catalogues(catalogue_id)`
  - 0..many children to 1 parent · [`table:catalogue.catalogues`](table-catalogue-catalogues.md)
- `events_pkey` · `PRIMARY KEY (event_id)`
- `events_reason_check` · `CHECK (access.has_text(reason))`
- `catalogue_chronology` · `CREATE INDEX catalogue_chronology ON catalogue.events USING btree (catalogue_id, revision DESC, event_id DESC)`
- `events_pkey` · `CREATE UNIQUE INDEX events_pkey ON catalogue.events USING btree (event_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON catalogue.events FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of owned by (catalogue) · [`sequence:catalogue.events_event_id_seq`](sequence-catalogue-events-event-id-seq.md)
- Target of reads (inferred) · [`routine:api.activity(timestamp with time zone,integer,integer)`](routine-api-activity-5662a8bfe1.md), [`routine:api.catalogue_history(uuid,bigint,integer)`](routine-api-catalogue-history-2a620576be.md)
- Target of writes (inferred) · [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md)
