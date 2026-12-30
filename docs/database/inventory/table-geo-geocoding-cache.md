# geo.geocoding_cache

[Home](../../README.md) · [Domain](../../domains/geo.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-geo.md)

Last approved result for identical scoped coordinates input, method and reference build.

**table** · internal · `010_moderation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep referenced builds and past decisions. Re-evaluate positions after address changes.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `domain` | `text` | no |  | Registered scope type that owns the revision. |
| `resource_id` | `uuid` | no |  | Scoped object key. If omitted on a request, check each operation independently. |
| `input_digest` | `text` | no |  | Fingerprint of the exact eligible, redacted request context. |
| `observation_id` | `uuid` | no |  | Exact position observation, including a result without a match. |
| `expires_at` | `timestamp with time zone` | no |  | Absolute expiry, exclusive. |

## Keys and rules

- `geocoding_cache_domain_resource_id_fkey` · `FOREIGN KEY (domain, resource_id) REFERENCES access.scopes(kind, id)`
  - 0..many children to 1 parent · [`table:access.scopes`](table-access-scopes.md)
- `geocoding_cache_observation_id_fkey` · `FOREIGN KEY (observation_id) REFERENCES geo.observations(observation_id)`
  - 0..many children to 1 parent · [`table:geo.observations`](table-geo-observations.md)
- `geocoding_cache_pkey` · `PRIMARY KEY (domain, resource_id, input_digest)`
- `geocoding_cache_pkey` · `CREATE UNIQUE INDEX geocoding_cache_pkey ON geo.geocoding_cache USING btree (domain, resource_id, input_digest)`

## Connections

- Target of reads (inferred) · [`routine:api.maintenance_sweep(integer,boolean)`](routine-api-maintenance-sweep-dccf7570d0.md), [`routine:api.position_request(text,uuid,uuid,uuid,uuid,uuid,text,uuid,uuid)`](routine-api-position-request-5705967ce8.md)
- Target of writes (inferred) · [`routine:api.maintenance_sweep(integer,boolean)`](routine-api-maintenance-sweep-dccf7570d0.md), [`routine:api.position_review(uuid,uuid,uuid,uuid,boolean,text)`](routine-api-position-review-d346eb7c72.md)
