# access.contact_protection_scopes

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Sticky propagation of a protection to an affected service identity.

**table** · internal · `002_access`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Protect credentials and identities. Retain decision history separately from expired request state.

Operator and identity data. Never forward hashes, invitations, session bindings or raw grants to the public.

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

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.contact_resolve(uuid,uuid,bigint,text)`](routine-api-contact-resolve-5df165da48.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md)
- Write · [`routine:api.contact_protect(uuid,uuid,uuid,uuid,bigint,text)`](routine-api-contact-protect-b80f4e4d2d.md)

## Connections

- Target of reads (inferred) · [`routine:access.contact_allowed(uuid,uuid,text,text,text)`](routine-access-contact-allowed-a413e106d0.md), [`routine:api.contact_resolve(uuid,uuid,bigint,text)`](routine-api-contact-resolve-5df165da48.md)
- Target of references (catalogue) · [`constraint:access.contact_protection_resolutions.contact_protection_resolutions_scope_id_fkey`](table-access-contact-protection-resolutions.md)
- Target of writes (inferred) · [`routine:api.contact_protect(uuid,uuid,uuid,uuid,bigint,text)`](routine-api-contact-protect-b80f4e4d2d.md)
