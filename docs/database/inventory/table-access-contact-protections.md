# access.contact_protections

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

One normalized private number or an uncertainty hold on behalf of one origin.

**table** · internal · `002_access`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Protect credentials and identities. Retain decision history separately from expired request state.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `protection_id` | `uuid` | no | gen_random_uuid() | Identifier of the original contact restriction. |
| `catalogue_id` | `uuid` | no |  | Local catalogue identity. A reference does not confer access. |
| `origin_id` | `uuid` | no |  | Identity where a restriction was raised. |
| `origin_revision` | `uuid` | no |  | Exact revision containing the sensitive value. |
| `phone_key` | `text` | yes |  | Null means the private number could not be disambiguated. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `contact_protections_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `contact_protections_pkey` · `PRIMARY KEY (protection_id)`
- `protection_catalogue` · `FOREIGN KEY (catalogue_id) REFERENCES catalogue.catalogues(catalogue_id)`
  - 0..many children to 1 parent · [`table:catalogue.catalogues`](table-catalogue-catalogues.md)
- `contact_protections_pkey` · `CREATE UNIQUE INDEX contact_protections_pkey ON access.contact_protections USING btree (protection_id)`
- `protection_origin` · `CREATE INDEX protection_origin ON access.contact_protections USING btree (catalogue_id, origin_id, origin_revision)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON access.contact_protections FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of reads (inferred) · [`routine:access.contact_allowed(uuid,uuid,text,text,text)`](routine-access-contact-allowed-a413e106d0.md), [`routine:ai.mask(text)`](routine-ai-mask-5ef08d5158.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.contact_resolve(uuid,uuid,bigint,text)`](routine-api-contact-resolve-5df165da48.md), [`routine:catalogue.contact_visible(uuid,uuid,text,text,text)`](routine-catalogue-contact-visible-b476830dde.md)
- Target of references (catalogue) · [`constraint:access.contact_protection_scopes.contact_protection_scopes_protection_id_fkey`](table-access-contact-protection-scopes.md)
- Target of writes (inferred) · [`routine:api.contact_protect(uuid,uuid,uuid,uuid,bigint,text)`](routine-api-contact-protect-b80f4e4d2d.md)
