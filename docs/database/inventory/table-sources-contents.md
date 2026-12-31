# sources.contents

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

Verified bytes identified by source and digest with a fixed size.

**table** · internal · `004_sources`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Originals follow scoped retention and suppression rules. Backups and live uses fence deletion.

Treat receipts, paths, original bytes and independent registry data as private. Check the exact source grant.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `content_id` | `uuid` | no | gen_random_uuid() | Identity of verified bytes inside a sharing domain. |
| `source_id` | `uuid` | no |  | Registered origin of the material. |
| `sha256` | `text` | no |  | Lowercase hexadecimal SHA-256 of exact bytes. |
| `byte_length` | `bigint` | no |  | File size in bytes. |

## Keys and rules

- `contents_byte_length_check` · `CHECK ((byte_length >= 0))`
- `contents_pkey` · `PRIMARY KEY (content_id)`
- `contents_sha256_check` · `CHECK ((sha256 ~ '^[0-9a-f]{64}$'::text))`
- `contents_source_id_content_id_key` · `UNIQUE (source_id, content_id)`
- `contents_source_id_fkey` · `FOREIGN KEY (source_id) REFERENCES sources.registry(source_id)`
  - 0..many children to 1 parent · [`table:sources.registry`](table-sources-registry.md)
- `contents_source_id_sha256_key` · `UNIQUE (source_id, sha256)`
- `contents_pkey` · `CREATE UNIQUE INDEX contents_pkey ON sources.contents USING btree (content_id)`
- `contents_source_id_content_id_key` · `CREATE UNIQUE INDEX contents_source_id_content_id_key ON sources.contents USING btree (source_id, content_id)`
- `contents_source_id_sha256_key` · `CREATE UNIQUE INDEX contents_source_id_sha256_key ON sources.contents USING btree (source_id, sha256)`

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.backup_manifest(uuid)`](routine-api-backup-manifest-bc3e1d5d7d.md), [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md), [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md), [`routine:api.evidence_read(uuid,uuid,uuid)`](routine-api-evidence-read-c0a4223164.md), [`routine:api.preparation_ingest(uuid,uuid,uuid,uuid,uuid,bytea,jsonb)`](routine-api-preparation-ingest-857755a211.md), [`routine:api.preparation_original(uuid,uuid,uuid)`](routine-api-preparation-original-aef746e67f.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:api.visitor_evidence(uuid,uuid)`](routine-api-visitor-evidence-b5805c9518.md)
- Write · [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md)

## Connections

- Target of reads (inferred) · [`routine:api.backup_manifest(uuid)`](routine-api-backup-manifest-bc3e1d5d7d.md), [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md), [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md), [`routine:sources.add_location(uuid,jsonb,boolean)`](routine-sources-add-location-9171c3c262.md), [`routine:sources.content_manifest()`](routine-sources-content-manifest-d773d01aa4.md), [`routine:sources.describe_object(uuid,uuid)`](routine-sources-describe-object-f4d5269cad.md)
- Target of references (catalogue) · [`constraint:sources.acquisitions.acquisitions_source_id_content_id_fkey`](table-sources-acquisitions.md), [`constraint:sources.backup_contents.backup_contents_content_id_fkey`](table-sources-backup-contents.md), [`constraint:sources.extractions.extractions_source_id_content_id_fkey`](table-sources-extractions.md), [`constraint:sources.storage_locations.storage_locations_content_id_fkey`](table-sources-storage-locations.md)
- Target of writes (inferred) · [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md)
