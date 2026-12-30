# geo.observations

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-geo.md)

Attributed position result. A recorded observation is not permission to publish.

**table** · internal · `010_moderation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep referenced builds and past decisions. Re-evaluate positions after address changes.

Keep requests, raw observations and attribution private. Project only authorized reference data or eligible positions.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `observation_id` | `uuid` | no | gen_random_uuid() | Exact position observation, including a result without a match. |
| `job_id` | `uuid` | no |  | Durable AI job identity, absent for ordinary interpretations. |
| `point` | `public.geometry(Point,4326)` | yes |  | Proposed longitude and latitude in WGS84. Null for no match. |
| `accuracy` | `text` | no |  | Precision category or explicit no-match result. |
| `attribution` | `text` | no |  | Text naming the source of the proposed coordinates. |
| `confidence` | `numeric` | yes |  | Optional score from zero to one. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `observations_accuracy_check` · `CHECK ((accuracy = ANY (ARRAY['entrance'::text, 'street'::text, 'approximate'::text, 'manual'::text, 'no_match'::text])))`
- `observations_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `observations_attribution_check` · `CHECK (access.has_text(attribution))`
- `observations_check` · `CHECK (((point IS NULL) = (accuracy = 'no_match'::text)))`
- `observations_confidence_check` · `CHECK (((confidence >= (0)::numeric) AND (confidence <= (1)::numeric)))`
- `observations_job_id_fkey` · `FOREIGN KEY (job_id) REFERENCES geo.position_jobs(job_id)`
  - 0..1 children to 1 parent · [`table:geo.position_jobs`](table-geo-position-jobs.md)
- `observations_job_id_key` · `UNIQUE (job_id)`
- `observations_pkey` · `PRIMARY KEY (observation_id)`
- `observations_job_id_key` · `CREATE UNIQUE INDEX observations_job_id_key ON geo.observations USING btree (job_id)`
- `observations_pkey` · `CREATE UNIQUE INDEX observations_pkey ON geo.observations USING btree (observation_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON geo.observations FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.position_observe(uuid,uuid,uuid,double precision,double precision,text,text,numeric)`](routine-api-position-observe-8bedb523e8.md), [`routine:api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)`](routine-api-position-request-5705967ce8.md), [`routine:api.position_review(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-position-review-d346eb7c72.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md)
- Write · [`routine:api.position_observe(uuid,uuid,uuid,double precision,double precision,text,text,numeric)`](routine-api-position-observe-8bedb523e8.md)

## Connections

- Target of mentions (inferred) · [`routine:api.position_observe(uuid,uuid,uuid,double precision,double precision,text,text,numeric)`](routine-api-position-observe-8bedb523e8.md)
- Target of reads (inferred) · [`routine:api.position_observe(uuid,uuid,uuid,double precision,double precision,text,text,numeric)`](routine-api-position-observe-8bedb523e8.md), [`routine:api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)`](routine-api-position-request-5705967ce8.md), [`routine:api.position_review(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-position-review-d346eb7c72.md), [`routine:catalogue."position"(jsonb,uuid,uuid,uuid,uuid,uuid)`](routine-catalogue-position-acc0ec283d.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md)
- Target of references (catalogue) · [`constraint:geo.geocoding_cache.geocoding_cache_observation_id_fkey`](table-geo-geocoding-cache.md), [`constraint:geo.reviews.reviews_observation_id_fkey`](table-geo-reviews.md)
- Target of writes (inferred) · [`routine:api.position_observe(uuid,uuid,uuid,double precision,double precision,text,text,numeric)`](routine-api-position-observe-8bedb523e8.md)
