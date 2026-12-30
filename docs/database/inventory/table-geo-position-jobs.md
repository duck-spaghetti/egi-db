# geo.position_jobs

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-geo.md)

Requested position for a pinned, scoped address and optional site binding.

**table** · internal · `010_moderation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep referenced builds and past decisions. Re-evaluate positions after address changes.

Keep requests, raw observations and attribution private. Project only authorized reference data or eligible positions.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `job_id` | `uuid` | no | gen_random_uuid() | Geographic request for the exact target, location, address and method. |
| `domain` | `text` | no |  | Preparation or catalogue that owns this position request. |
| `resource_id` | `uuid` | no |  | Preparation or catalogue in which the position is requested. |
| `target_id` | `uuid` | no |  | Stable item or catalogue listing within the specified scope. |
| `target_version` | `uuid` | no |  | Expected item or listing version for the requested work. |
| `binding_id` | `uuid` | yes |  | Service-to-location binding key. Null on a common service fact. |
| `binding_version` | `uuid` | yes |  | Exact binding and overrides, preserved across unrelated service edits. |
| `location_revision` | `uuid` | no |  | Pinned location revision supplying the site. |
| `address_id` | `uuid` | no |  | Stable address identity inside a location. |
| `method` | `text` | no |  | Geocoding method used to derive this exact address request. |
| `snapshot_id` | `uuid` | yes |  | Pinned ANNCSU build identity. |
| `input_digest` | `text` | no |  | Digest of exact address, method version and reference build. |
| `request_key` | `uuid` | no |  | Caller-assigned retry identifier within the actor and target. |
| `actor_id` | `uuid` | no |  | Actor who requested verification of this position. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `expires_at` | `timestamp with time zone` | no | (clock_timestamp() + '24:00:00'::interval) | Exclusive expiry of the request to observe this position. |

## Keys and rules

- `position_jobs_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `position_jobs_actor_id_request_key_key` · `UNIQUE (actor_id, request_key)`
- `position_jobs_check` · `CHECK (((binding_id IS NULL) = (binding_version IS NULL)))`
- `position_jobs_domain_check` · `CHECK ((domain = ANY (ARRAY['preparation'::text, 'catalogue'::text])))`
- `position_jobs_domain_resource_id_fkey` · `FOREIGN KEY (domain, resource_id) REFERENCES access.scopes(kind, id)`
  - 0..many children to 1 parent · [`table:access.scopes`](table-access-scopes.md)
- `position_jobs_location_revision_address_id_fkey` · `FOREIGN KEY (location_revision, address_id) REFERENCES cards.addresses(revision_id, address_id)`
  - 0..many children to 1 parent · [`table:cards.addresses`](table-cards-addresses.md)
- `position_jobs_method_check` · `CHECK (access.has_text(method))`
- `position_jobs_pkey` · `PRIMARY KEY (job_id)`
- `position_jobs_snapshot_id_fkey` · `FOREIGN KEY (snapshot_id) REFERENCES geo.address_builds(snapshot_id)`
  - 0..many children to 0..1 parent · [`table:geo.address_builds`](table-geo-address-builds.md)
- `position_jobs_actor_id_request_key_key` · `CREATE UNIQUE INDEX position_jobs_actor_id_request_key_key ON geo.position_jobs USING btree (actor_id, request_key)`
- `position_jobs_pkey` · `CREATE UNIQUE INDEX position_jobs_pkey ON geo.position_jobs USING btree (job_id)`
- `target_positions` · `CREATE INDEX target_positions ON geo.position_jobs USING btree (domain, resource_id, target_id, location_revision, binding_version)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.position_observe(uuid,uuid,uuid,double precision,double precision,text,text,numeric)`](routine-api-position-observe-8bedb523e8.md), [`routine:api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)`](routine-api-position-request-5705967ce8.md), [`routine:api.position_review(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-position-review-d346eb7c72.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md)
- Write · [`routine:api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)`](routine-api-position-request-5705967ce8.md)

## Connections

- Target of mentions (inferred) · [`routine:api.position_observe(uuid,uuid,uuid,double precision,double precision,text,text,numeric)`](routine-api-position-observe-8bedb523e8.md), [`routine:api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)`](routine-api-position-request-5705967ce8.md), [`routine:api.position_review(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-position-review-d346eb7c72.md), [`routine:geo.require_job(uuid,uuid,uuid)`](routine-geo-require-job-7f53ea347b.md)
- Target of reads (inferred) · [`routine:api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)`](routine-api-position-request-5705967ce8.md), [`routine:catalogue."position"(jsonb,uuid,uuid,uuid,uuid,uuid)`](routine-catalogue-position-acc0ec283d.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md), [`routine:geo.require_job(uuid,uuid,uuid)`](routine-geo-require-job-7f53ea347b.md)
- Target of references (catalogue) · [`constraint:geo.observations.observations_job_id_fkey`](table-geo-observations.md)
- Target of writes (inferred) · [`routine:api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)`](routine-api-position-request-5705967ce8.md)
