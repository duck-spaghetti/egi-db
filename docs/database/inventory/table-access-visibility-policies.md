# access.visibility_policies

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Immediate masking decisions applied to current and historical presentations.

**table** · internal · `002_access`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Protect credentials and identities. Retain decision history separately from expired request state.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `policy_id` | `bigint` | no | identity always | Identifier for one policy decision. |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `kind` | `text` | no |  | Discriminator constrained to the supported kinds in this domain. |
| `target_id` | `uuid` | no |  | Object to mask in this catalogue. |
| `hidden` | `boolean` | no |  | True for a restriction and false for a later lifting decision. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `changed_at` | `timestamp with time zone` | no | clock_timestamp() | Instant of the most recent decision. |

## Keys and rules

- `visibility_catalogue` · `FOREIGN KEY (catalogue_id) REFERENCES catalogue.catalogues(catalogue_id)`
  - 0..many children to 1 parent · [`table:catalogue.catalogues`](table-catalogue-catalogues.md)
- `visibility_policies_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `visibility_policies_kind_check` · `CHECK ((kind = ANY (ARRAY['listing'::text, 'location'::text, 'address'::text, 'point'::text])))`
- `visibility_policies_pkey` · `PRIMARY KEY (policy_id)`
- `visibility_policies_reason_check` · `CHECK (access.has_text(reason))`
- `visibility_latest` · `CREATE INDEX visibility_latest ON access.visibility_policies USING btree (catalogue_id, kind, target_id, policy_id DESC)`
- `visibility_policies_pkey` · `CREATE UNIQUE INDEX visibility_policies_pkey ON access.visibility_policies USING btree (policy_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON access.visibility_policies FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of owned by (catalogue) · [`sequence:access.visibility_policies_policy_id_seq`](sequence-access-visibility-policies-policy-id-seq.md)
- Target of reads (inferred) · [`routine:access.hidden(uuid,text,uuid)`](routine-access-hidden-c06bf960ff.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md), [`routine:catalogue.visible(uuid,uuid)`](routine-catalogue-visible-b68977b35b.md)
- Target of writes (inferred) · [`routine:api.visibility_set(uuid,text,uuid,boolean,bigint,text)`](routine-api-visibility-set-2d9d6ad222.md)
