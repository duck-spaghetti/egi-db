# sources.storage_locations

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

Private location of verified bytes, including independent recovery locations.

**table** · internal · `004_sources`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Originals follow scoped retention and suppression rules. Backups and live uses fence deletion.

Treat receipts, paths, original bytes and independent registry data as private. Check the exact source grant.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `location_id` | `uuid` | no | gen_random_uuid() | Verified private object location identifier. |
| `content_id` | `uuid` | no |  | Identity of verified bytes inside a sharing domain. |
| `region` | `text` | no |  | Private storage region. |
| `bucket` | `text` | no |  | Private storage bucket within its region. |
| `object_key` | `text` | no |  | Relative object identifier. Never expose it as a download URL. |
| `recovered` | `boolean` | no | false | True only for a separately verified recovery location. |
| `verified_at` | `timestamp with time zone` | no | clock_timestamp() | Time the trusted writer reported a successful check. |

## Keys and rules

- `storage_locations_content_id_fkey` · `FOREIGN KEY (content_id) REFERENCES sources.contents(content_id)`
  - 0..many children to 1 parent · [`table:sources.contents`](table-sources-contents.md)
- `storage_locations_pkey` · `PRIMARY KEY (location_id)`
- `storage_locations_region_bucket_object_key_key` · `UNIQUE (region, bucket, object_key)`
- `storage_by_content` · `CREATE INDEX storage_by_content ON sources.storage_locations USING btree (content_id, recovered DESC, verified_at DESC)`
- `storage_locations_pkey` · `CREATE UNIQUE INDEX storage_locations_pkey ON sources.storage_locations USING btree (location_id)`
- `storage_locations_region_bucket_object_key_key` · `CREATE UNIQUE INDEX storage_locations_region_bucket_object_key_key ON sources.storage_locations USING btree (region, bucket, object_key)`
- `reserved_key` · `CREATE TRIGGER reserved_key BEFORE INSERT ON sources.storage_locations FOR EACH ROW EXECUTE FUNCTION sources.check_visitor_key()`
  - [`routine:sources.check_visitor_key()`](routine-sources-check-visitor-key-242b6294b1.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.backup_manifest(uuid)`](routine-api-backup-manifest-bc3e1d5d7d.md), [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md), [`routine:api.evidence_read(uuid,uuid,uuid)`](routine-api-evidence-read-c0a4223164.md), [`routine:api.preparation_ingest(uuid,uuid,uuid,uuid,uuid,bytea,jsonb)`](routine-api-preparation-ingest-857755a211.md), [`routine:api.preparation_original(uuid,uuid,uuid)`](routine-api-preparation-original-aef746e67f.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_disposal(integer)`](routine-api-visitor-disposal-32623208db.md), [`routine:api.visitor_disposed(uuid,jsonb)`](routine-api-visitor-disposed-063f1e6c00.md), [`routine:api.visitor_evidence(uuid,uuid)`](routine-api-visitor-evidence-b5805c9518.md), [`routine:api.visitor_upload_finish(uuid,jsonb,text)`](routine-api-visitor-upload-finish-f003dd94d0.md)
- Write · [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md)

## Connections

- Target of reads (inferred) · [`routine:api.visitor_disposal(integer)`](routine-api-visitor-disposal-32623208db.md), [`routine:api.visitor_disposed(uuid,jsonb)`](routine-api-visitor-disposed-063f1e6c00.md), [`routine:api.visitor_upload_finish(uuid,jsonb,text)`](routine-api-visitor-upload-finish-f003dd94d0.md), [`routine:sources.add_location(uuid,jsonb,boolean)`](routine-sources-add-location-9171c3c262.md), [`routine:sources.content_manifest()`](routine-sources-content-manifest-d773d01aa4.md), [`routine:sources.describe_object(uuid,uuid)`](routine-sources-describe-object-f4d5269cad.md)
- Target of writes (inferred) · [`routine:sources.add_location(uuid,jsonb,boolean)`](routine-sources-add-location-9171c3c262.md)
