# access.automation_policies

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Versioned, explicit delegation for one machine, source, catalogue, operation and territory.

**table** · internal · `002_access`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Protect credentials and identities. Retain decision history separately from expired request state.

Operator and identity data. Never forward hashes, invitations, session bindings or raw grants to the public.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `policy_id` | `uuid` | no | gen_random_uuid() | Identifier for one policy decision. |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `source_id` | `uuid` | no |  | Registered origin of the material. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `territory_id` | `uuid` | yes |  | Geographic scope. Null leaves this rule independent of territory. |
| `operation` | `text` | no |  | Named operation within this authorization boundary. |
| `version` | `integer` | no |  | Monotone revision number in this scope, starting at one. |
| `enabled` | `boolean` | no |  | Whether the binding is effective. |
| `approved_by` | `uuid` | no |  | Actor authorizing this version. |
| `approved_at` | `timestamp with time zone` | no | clock_timestamp() | Instant of approval. |

## Keys and rules

- `automated_area` · `FOREIGN KEY (territory_id) REFERENCES geo.territories(territory_id)`
  - 0..many children to 0..1 parent · [`table:geo.territories`](table-geo-territories.md)
- `automated_origin` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)`
  - 0..many children to 1 parent · [`table:sources.registry`](table-sources-registry.md)
- `automation_catalogue` · `FOREIGN KEY (catalogue_id) REFERENCES catalogue.catalogues(catalogue_id)`
  - 0..many children to 1 parent · [`table:catalogue.catalogues`](table-catalogue-catalogues.md)
- `automation_policies_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `automation_policies_approved_by_fkey` · `FOREIGN KEY (approved_by) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `automation_policies_catalogue_id_source_id_actor_id_territo_key` · `UNIQUE NULLS NOT DISTINCT (catalogue_id, source_id, actor_id, territory_id, operation, version)`
- `automation_policies_operation_check` · `CHECK ((operation = ANY (ARRAY['adopt'::text, 'activate'::text])))`
- `automation_policies_pkey` · `PRIMARY KEY (policy_id)`
- `automation_policies_version_check` · `CHECK ((version > 0))`
- `automation_policies_catalogue_id_source_id_actor_id_territo_key` · `CREATE UNIQUE INDEX automation_policies_catalogue_id_source_id_actor_id_territo_key ON access.automation_policies USING btree (catalogue_id, source_id, actor_id, territory_id, operation, version) NULLS NOT DISTINCT`
- `automation_policies_pkey` · `CREATE UNIQUE INDEX automation_policies_pkey ON access.automation_policies USING btree (policy_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON access.automation_policies FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.adoption_apply(uuid,uuid,uuid,text)`](routine-api-adoption-apply-70afd92bc1.md), [`routine:api.adoption_stage(uuid,uuid,uuid,uuid,bigint,uuid[],boolean,jsonb,uuid)`](routine-api-adoption-stage-daecdbc7ce.md), [`routine:api.automation_grant(uuid,uuid,uuid,uuid,text,boolean,text)`](routine-api-automation-grant-e93dcf4b36.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md)
- Write · [`routine:api.automation_grant(uuid,uuid,uuid,uuid,text,boolean,text)`](routine-api-automation-grant-e93dcf4b36.md)

## Connections

- Target of reads (inferred) · [`routine:api.automation_grant(uuid,uuid,uuid,uuid,text,boolean,text)`](routine-api-automation-grant-e93dcf4b36.md), [`routine:catalogue.automated(uuid,uuid,uuid,text)`](routine-catalogue-automated-5e424dc598.md)
- Target of writes (inferred) · [`routine:api.automation_grant(uuid,uuid,uuid,uuid,text,boolean,text)`](routine-api-automation-grant-e93dcf4b36.md)
