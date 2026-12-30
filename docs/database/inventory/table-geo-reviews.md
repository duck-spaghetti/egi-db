# geo.reviews

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-geo.md)

One human decision on one exact position candidate.

**table** · internal · `010_moderation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep referenced builds and past decisions. Re-evaluate positions after address changes.

Keep requests, raw observations and attribution private. Project only authorized reference data or eligible positions.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `review_id` | `uuid` | no | gen_random_uuid() | Decision identifier binding a review to an exact candidate. |
| `observation_id` | `uuid` | no |  | Exact position observation, including a result without a match. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `approved` | `boolean` | no |  | Whether the candidate passed this review. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `sequence` | `bigint` | no | identity always | Server-assigned ordering independent of the wall clock. |

## Keys and rules

- `reviews_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `reviews_observation_id_fkey` · `FOREIGN KEY (observation_id) REFERENCES geo.observations(observation_id)`
  - 0..1 children to 1 parent · [`table:geo.observations`](table-geo-observations.md)
- `reviews_observation_id_key` · `UNIQUE (observation_id)`
- `reviews_pkey` · `PRIMARY KEY (review_id)`
- `reviews_reason_check` · `CHECK (access.has_text(reason))`
- `reviews_sequence_key` · `UNIQUE (sequence)`
- `reviews_observation_id_key` · `CREATE UNIQUE INDEX reviews_observation_id_key ON geo.reviews USING btree (observation_id)`
- `reviews_pkey` · `CREATE UNIQUE INDEX reviews_pkey ON geo.reviews USING btree (review_id)`
- `reviews_sequence_key` · `CREATE UNIQUE INDEX reviews_sequence_key ON geo.reviews USING btree (sequence)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON geo.reviews FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.activity(timestamp with time zone,integer,integer)`](routine-api-activity-5662a8bfe1.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md)
- Write · [`routine:api.position_review(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-position-review-d346eb7c72.md)

## Connections

- Target of owned by (catalogue) · [`sequence:geo.reviews_sequence_seq`](sequence-geo-reviews-sequence-seq.md)
- Target of reads (inferred) · [`routine:api.activity(timestamp with time zone,integer,integer)`](routine-api-activity-5662a8bfe1.md), [`routine:catalogue."position"(jsonb,uuid,uuid,uuid,uuid,uuid)`](routine-catalogue-position-acc0ec283d.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md)
- Target of references (catalogue) · [`constraint:catalogue.release_positions.release_positions_review_id_fkey`](table-catalogue-release-positions.md)
- Target of writes (inferred) · [`routine:api.position_review(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-position-review-d346eb7c72.md)
