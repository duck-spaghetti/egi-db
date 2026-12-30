# access.scopes

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Registered authorization boundaries. A UUID alone never grants access.

**table** · internal · `002_access`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Protect credentials and identities. Retain decision history separately from expired request state.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `kind` | `text` | no |  | Discriminator constrained to the supported kinds in this domain. |
| `id` | `uuid` | no |  | UUID of the registered target in this scope kind. |
| `created_by` | `uuid` | no |  | Creating actor. The first invitation is issued by the administrator before an actor exists. |

## Keys and rules

- `scopes_created_by_fkey` · `FOREIGN KEY (created_by) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `scopes_kind_check` · `CHECK ((kind = ANY (ARRAY['source'::text, 'preparation'::text, 'catalogue'::text, 'territory'::text])))`
- `scopes_pkey` · `PRIMARY KEY (kind, id)`
- `scopes_pkey` · `CREATE UNIQUE INDEX scopes_pkey ON access.scopes USING btree (kind, id)`

## Connections

- Target of reads (inferred) · [`routine:api.set_grants(text,uuid,uuid,text[])`](routine-api-set-grants-d36334733a.md)
- Target of references (catalogue) · [`constraint:access.grants.grants_kind_resource_id_fkey`](table-access-grants.md), [`constraint:cards.entity_revisions.entity_revisions_domain_resource_id_fkey`](table-cards-entity-revisions.md), [`constraint:geo.geocoding_cache.geocoding_cache_domain_resource_id_fkey`](table-geo-geocoding-cache.md), [`constraint:geo.position_jobs.position_jobs_domain_resource_id_fkey`](table-geo-position-jobs.md)
- Target of writes (inferred) · [`routine:access.open_scope(text,uuid,uuid,text[])`](routine-access-open-scope-42e4d85b5a.md)
