# access.contact_protection_scopes

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Sticky propagation of a protection to an affected service identity.

**table** · internal · `002_access`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Protect credentials and identities. Retain decision history separately from expired request state.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `scope_id` | `uuid` | no | gen_random_uuid() | Individual application of one restriction. |
| `protection_id` | `uuid` | no |  | Identifier of the original contact restriction. |
| `subject_id` | `uuid` | no |  | Subject identity to which the rule applies. |

## Keys and rules

- `contact_protection_scopes_pkey` · `PRIMARY KEY (scope_id)`
- `contact_protection_scopes_protection_id_fkey` · `FOREIGN KEY (protection_id) REFERENCES access.contact_protections(protection_id)`
  - 0..many children to 1 parent · [`table:access.contact_protections`](table-access-contact-protections.md)
- `contact_protection_scopes_subject_id_protection_id_key` · `UNIQUE (subject_id, protection_id)`
- `contact_protection_scopes_pkey` · `CREATE UNIQUE INDEX contact_protection_scopes_pkey ON access.contact_protection_scopes USING btree (scope_id)`
- `contact_protection_scopes_subject_id_protection_id_key` · `CREATE UNIQUE INDEX contact_protection_scopes_subject_id_protection_id_key ON access.contact_protection_scopes USING btree (subject_id, protection_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON access.contact_protection_scopes FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of reads (inferred) · [`routine:access.contact_allowed(uuid,uuid,text,text,text)`](routine-access-contact-allowed-a413e106d0.md), [`routine:api.contact_resolve(uuid,uuid,bigint,text)`](routine-api-contact-resolve-5df165da48.md)
- Target of references (catalogue) · [`constraint:access.contact_protection_resolutions.contact_protection_resolutions_scope_id_fkey`](table-access-contact-protection-resolutions.md)
- Target of writes (inferred) · [`routine:api.contact_protect(uuid,uuid,uuid,uuid,bigint,text)`](routine-api-contact-protect-b80f4e4d2d.md)
