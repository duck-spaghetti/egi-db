# catalogue.verifications

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

One attributed assessment of a listing version, optionally expiring.

**table** · internal · `010_moderation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Keep historical selection and decisions. Recheck current visibility on every outward read.

Assignments, submissions, decisions and support are private. Public release data still require current policy checks.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `verification_id` | `uuid` | no | gen_random_uuid() | Exact attributed verification of a listing version. |
| `listing_version` | `uuid` | no |  | Exact listing revision identifier. |
| `status` | `text` | no |  | Assessment of the exact listing version, including disputes and withdrawals. |
| `actor_id` | `uuid` | no |  | Human or registered service actor responsible for this action. |
| `method` | `text` | no |  | How the listing was checked, for example by calling its provider. |
| `reason` | `text` | no |  | Rationale supplied by the responsible actor. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |
| `valid_until` | `timestamp with time zone` | yes |  | Optional exclusive expiry of the attestation. |
| `sequence` | `bigint` | no | identity always | Server-assigned ordering independent of the wall clock. |

## Keys and rules

- `verifications_actor_id_fkey` · `FOREIGN KEY (actor_id) REFERENCES access.actors(actor_id)`
  - 0..many children to 1 parent · [`table:access.actors`](table-access-actors.md)
- `verifications_check` · `CHECK (((valid_until IS NULL) OR (valid_until > created_at)))`
- `verifications_listing_version_fkey` · `FOREIGN KEY (listing_version) REFERENCES catalogue.listing_versions(listing_version)`
  - 0..many children to 1 parent · [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md)
- `verifications_method_check` · `CHECK (access.has_text(method))`
- `verifications_pkey` · `PRIMARY KEY (verification_id)`
- `verifications_reason_check` · `CHECK (access.has_text(reason))`
- `verifications_sequence_key` · `UNIQUE (sequence)`
- `verifications_status_check` · `CHECK ((status = ANY (ARRAY['verified'::text, 'unknown'::text, 'disputed'::text, 'withdrawn'::text])))`
- `last_verification` · `CREATE INDEX last_verification ON catalogue.verifications USING btree (listing_version, sequence DESC)`
- `verifications_pkey` · `CREATE UNIQUE INDEX verifications_pkey ON catalogue.verifications USING btree (verification_id)`
- `verifications_sequence_key` · `CREATE UNIQUE INDEX verifications_sequence_key ON catalogue.verifications USING btree (sequence)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON catalogue.verifications FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.catalogue_detail(jsonb,uuid,uuid,jsonb)`](routine-api-catalogue-detail-0904ebb713.md), [`routine:api.catalogue_export(jsonb,jsonb)`](routine-api-catalogue-export-123e863524.md), [`routine:api.catalogue_facets(jsonb,jsonb)`](routine-api-catalogue-facets-d8714f2ac9.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.catalogue_header(jsonb,jsonb)`](routine-api-catalogue-header-eabdbb425e.md), [`routine:api.catalogue_lineage(jsonb,uuid,uuid)`](routine-api-catalogue-lineage-e1838fccba.md), [`routine:api.catalogue_opening(jsonb,uuid,uuid,text,uuid,boolean)`](routine-api-catalogue-opening-5c683427c9.md), [`routine:api.catalogue_rows(jsonb,jsonb,integer,integer,text)`](routine-api-catalogue-rows-646098cfdf.md), [`routine:api.catalogue_supplements(jsonb,uuid[])`](routine-api-catalogue-supplements-7d05067a97.md), [`routine:api.hsds_rows(jsonb,text,integer,integer)`](routine-api-hsds-rows-7539d9c7e7.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.release_freeze(uuid,uuid,bigint,uuid,text,uuid)`](routine-api-release-freeze-ba957a1017.md), [`routine:api.release_review(uuid,uuid,boolean,text,uuid)`](routine-api-release-review-c9e274b336.md)
- Write · [`routine:api.verify_listing(uuid,uuid,uuid,text,text,text,timestamp with time zone)`](routine-api-verify-listing-9228dd68a6.md)

## Connections

- Target of owned by (catalogue) · [`sequence:catalogue.verifications_sequence_seq`](sequence-catalogue-verifications-sequence-seq.md)
- Target of reads (inferred) · [`routine:catalogue.assert_releasable(catalogue.releases,uuid)`](routine-catalogue-assert-releasable-52dbd4fb25.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md), [`routine:catalogue.present(jsonb,uuid,uuid,uuid,uuid,uuid[],text)`](routine-catalogue-present-1058ad23a2.md)
- Target of references (catalogue) · [`constraint:catalogue.release_entries.release_entries_verification_id_fkey`](table-catalogue-release-entries.md)
- Target of writes (inferred) · [`routine:api.verify_listing(uuid,uuid,uuid,text,text,text,timestamp with time zone)`](routine-api-verify-listing-9228dd68a6.md)
