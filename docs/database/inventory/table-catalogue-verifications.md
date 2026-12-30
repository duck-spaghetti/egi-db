# catalogue.verifications

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

One attributed assessment of a listing version, optionally expiring.

**table** · internal · `010_moderation`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Keep historical selection and decisions. Recheck current visibility on every outward read.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `verification_id` | `uuid` | no | gen_random_uuid() | Exact attributed verification of a listing version. |
| `listing_version` | `uuid` | no |  | Exact listing revision identifier. |
| `status` | `text` | no |  | Current lifecycle state. |
| `actor_id` | `uuid` | no |  | Human or registered machine responsible for this row. An unauthenticated event has no actor. |
| `method` | `text` | no |  | Algorithm or extraction method name. |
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

## Connections

- Target of owned by (catalogue) · [`sequence:catalogue.verifications_sequence_seq`](sequence-catalogue-verifications-sequence-seq.md)
- Target of reads (inferred) · [`routine:catalogue.assert_releasable(catalogue.releases,uuid)`](routine-catalogue-assert-releasable-52dbd4fb25.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md), [`routine:catalogue.pin_work(catalogue.releases)`](routine-catalogue-pin-work-7bc720264f.md), [`routine:catalogue.present(jsonb,uuid,uuid,uuid,uuid,uuid[],text)`](routine-catalogue-present-1058ad23a2.md)
- Target of references (catalogue) · [`constraint:catalogue.release_entries.release_entries_verification_id_fkey`](table-catalogue-release-entries.md)
- Target of writes (inferred) · [`routine:api.verify_listing(uuid,uuid,uuid,text,text,text,timestamp with time zone)`](routine-api-verify-listing-9228dd68a6.md)
