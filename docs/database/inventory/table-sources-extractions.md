# sources.extractions

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

One derived document version produced from an exact acquisition.

**table** · internal · `004_sources`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Originals follow scoped retention and suppression rules. Backups and live uses fence deletion.

Treat receipts, paths, original bytes and independent registry data as private. Check the exact source grant.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `extraction_id` | `uuid` | no | gen_random_uuid() | One immutable derived output. Omission selects the original where supported. |
| `source_id` | `uuid` | no |  | Registered origin of the material. |
| `acquisition_id` | `uuid` | no |  | Exact observation of an original, independent of byte identity. |
| `operation_id` | `uuid` | no |  | Durable request identity, committed before external work. |
| `content_id` | `uuid` | no |  | Identity of verified bytes inside a sharing domain. |
| `media_type` | `text` | no |  | Media type of the bytes at this observation. |
| `method` | `text` | no |  | Algorithm or extraction method name. |
| `version` | `text` | no |  | Producer version of the extraction method. |
| `configuration` | `jsonb` | no |  | Frozen parameters for this operation. |
| `created_at` | `timestamp with time zone` | no | clock_timestamp() | Time the row was recorded, as an absolute instant. |

## Keys and rules

- `extractions_acquisition_id_extraction_id_key` · `UNIQUE (acquisition_id, extraction_id)`
- `extractions_media_type_check` · `CHECK (access.has_text(media_type))`
- `extractions_method_check` · `CHECK (access.has_text(method))`
- `extractions_operation_id_fkey` · `FOREIGN KEY (operation_id) REFERENCES sources.intents(operation_id)`
  - 0..1 children to 1 parent · [`table:sources.intents`](table-sources-intents.md)
- `extractions_operation_id_key` · `UNIQUE (operation_id)`
- `extractions_pkey` · `PRIMARY KEY (extraction_id)`
- `extractions_source_id_acquisition_id_fkey` · `FOREIGN KEY (source_id, acquisition_id) REFERENCES sources.acquisitions(source_id, acquisition_id)`
  - 0..many children to 1 parent · [`table:sources.acquisitions`](table-sources-acquisitions.md)
- `extractions_source_id_content_id_fkey` · `FOREIGN KEY (source_id, content_id) REFERENCES sources.contents(source_id, content_id)`
  - 0..many children to 1 parent · [`table:sources.contents`](table-sources-contents.md)
- `extractions_version_check` · `CHECK (access.has_text(version))`
- `extractions_acquisition_id_extraction_id_key` · `CREATE UNIQUE INDEX extractions_acquisition_id_extraction_id_key ON sources.extractions USING btree (acquisition_id, extraction_id)`
- `extractions_of_content` · `CREATE INDEX extractions_of_content ON sources.extractions USING btree (content_id)`
- `extractions_operation_id_key` · `CREATE UNIQUE INDEX extractions_operation_id_key ON sources.extractions USING btree (operation_id)`
- `extractions_pkey` · `CREATE UNIQUE INDEX extractions_pkey ON sources.extractions USING btree (extraction_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON sources.extractions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.evidence_read(uuid,uuid,uuid)`](routine-api-evidence-read-c0a4223164.md), [`routine:api.preparation_ingest(uuid,uuid,uuid,uuid,uuid,bytea,jsonb)`](routine-api-preparation-ingest-857755a211.md), [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.preparation_original(uuid,uuid,uuid)`](routine-api-preparation-original-aef746e67f.md), [`routine:api.retention_plan()`](routine-api-retention-plan-23caf2afc4.md), [`routine:api.visitor_evidence(uuid,uuid)`](routine-api-visitor-evidence-b5805c9518.md)
- Write · [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md)

## Connections

- Target of mentions (inferred) · [`routine:sources.describe_object(uuid,uuid)`](routine-sources-describe-object-f4d5269cad.md)
- Target of reads (inferred) · [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.retention_plan()`](routine-api-retention-plan-23caf2afc4.md), [`routine:sources.describe_object(uuid,uuid)`](routine-sources-describe-object-f4d5269cad.md)
- Target of references (catalogue) · [`constraint:preparation.acquisition_records.acquisition_records_acquisition_id_extraction_id_fkey`](table-preparation-acquisition-records.md), [`constraint:sources.cm_aliases.cm_aliases_acquisition_id_extraction_id_fkey`](table-sources-cm-aliases.md)
- Target of writes (inferred) · [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md)
