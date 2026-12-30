# access.contact_protections

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

One normalized private number or an uncertainty hold on behalf of one origin.

**table** · internal · `002_access`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Protect credentials and identities. Retain decision history separately from expired request state.

Operator and identity data. Never forward hashes, invitations, session bindings or raw grants to the public.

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

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.ai_claim(uuid)`](routine-api-ai-claim-52bf9f3055.md), [`routine:api.ai_dispatch(uuid,uuid)`](routine-api-ai-dispatch-7eb757fb13.md), [`routine:api.ai_finish(uuid,uuid,uuid,jsonb,jsonb)`](routine-api-ai-finish-4ee151fe96.md), [`routine:api.ai_heartbeat(uuid,uuid,uuid)`](routine-api-ai-heartbeat-b8f5cdad08.md), [`routine:api.ai_read(uuid,uuid,integer)`](routine-api-ai-read-d3e87e6658.md), [`routine:api.ai_request(uuid,uuid,uuid)`](routine-api-ai-request-d5a54343f0.md), [`routine:api.ai_select(uuid,uuid,uuid,text,uuid,text,text)`](routine-api-ai-select-35ff529228.md), [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.contact_resolve(uuid,uuid,bigint,text)`](routine-api-contact-resolve-5df165da48.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md)
- Write · [`routine:api.contact_protect(uuid,uuid,uuid,uuid,bigint,text)`](routine-api-contact-protect-b80f4e4d2d.md)

## Connections

- Target of reads (inferred) · [`routine:access.contact_allowed(uuid,uuid,text,text,text)`](routine-access-contact-allowed-a413e106d0.md), [`routine:ai.mask(text)`](routine-ai-mask-5ef08d5158.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.contact_resolve(uuid,uuid,bigint,text)`](routine-api-contact-resolve-5df165da48.md), [`routine:catalogue.contact_visible(uuid,uuid,text,text,text)`](routine-catalogue-contact-visible-b476830dde.md)
- Target of references (catalogue) · [`constraint:access.contact_protection_scopes.contact_protection_scopes_protection_id_fkey`](table-access-contact-protection-scopes.md)
- Target of writes (inferred) · [`routine:api.contact_protect(uuid,uuid,uuid,uuid,bigint,text)`](routine-api-contact-protect-b80f4e4d2d.md)
