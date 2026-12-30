# sources.acquisitions

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

One observed copy of a resource. Equal bytes can have independent histories.

**table** · internal · `004_sources`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

Originals follow scoped retention and suppression rules. Backups and live uses fence deletion.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `acquisition_id` | `uuid` | no | gen_random_uuid() | Exact observation of an original, independent of byte identity. |
| `source_id` | `uuid` | no |  | Registered origin of the material. |
| `resource_id` | `uuid` | no |  | Monitored resource observed in this acquisition. |
| `operation_id` | `uuid` | no |  | Durable request identity, committed before external work. |
| `content_id` | `uuid` | no |  | Identity of verified bytes inside a sharing domain. |
| `media_type` | `text` | no |  | Media type of the bytes at this observation. |
| `acquired_at` | `timestamp with time zone` | yes |  | Source observation instant. Null retains unknown timing. |
| `provenance` | `jsonb` | no |  | Original attestations from the trusted producer. |
| `edition` | `jsonb` | yes |  | Optional delivery UUID, member key, file format and character encoding. |
| `received_at` | `timestamp with time zone` | no | clock_timestamp() | Instant the database accepted the observation. |

## Keys and rules

- `acquisitions_media_type_check` · `CHECK (access.has_text(media_type))`
- `acquisitions_operation_id_fkey` · `FOREIGN KEY (operation_id) REFERENCES sources.intents(operation_id)`
  - 0..1 children to 1 parent · [`table:sources.intents`](table-sources-intents.md)
- `acquisitions_operation_id_key` · `UNIQUE (operation_id)`
- `acquisitions_pkey` · `PRIMARY KEY (acquisition_id)`
- `acquisitions_source_id_acquisition_id_key` · `UNIQUE (source_id, acquisition_id)`
- `acquisitions_source_id_content_id_fkey` · `FOREIGN KEY (source_id, content_id) REFERENCES sources.contents(source_id, content_id)`
  - 0..many children to 1 parent · [`table:sources.contents`](table-sources-contents.md)
- `acquisitions_source_id_resource_id_fkey` · `FOREIGN KEY (source_id, resource_id) REFERENCES sources.resources(source_id, resource_id)`
  - 0..many children to 1 parent · [`table:sources.resources`](table-sources-resources.md)
- `acquisitions_of_content` · `CREATE INDEX acquisitions_of_content ON sources.acquisitions USING btree (content_id)`
- `acquisitions_operation_id_key` · `CREATE UNIQUE INDEX acquisitions_operation_id_key ON sources.acquisitions USING btree (operation_id)`
- `acquisitions_pkey` · `CREATE UNIQUE INDEX acquisitions_pkey ON sources.acquisitions USING btree (acquisition_id)`
- `acquisitions_source_id_acquisition_id_key` · `CREATE UNIQUE INDEX acquisitions_source_id_acquisition_id_key ON sources.acquisitions USING btree (source_id, acquisition_id)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON sources.acquisitions FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## Connections

- Target of mentions (inferred) · [`routine:sources.describe_object(uuid,uuid)`](routine-sources-describe-object-f4d5269cad.md)
- Target of reads (inferred) · [`routine:ai.input(uuid,uuid,uuid,uuid)`](routine-ai-input-c263b5b56d.md), [`routine:api.ai_read(uuid,uuid,integer)`](routine-api-ai-read-d3e87e6658.md), [`routine:api.catalogue_field_evidence(jsonb,uuid,uuid,uuid,text)`](routine-api-catalogue-field-evidence-6559d6c911.md), [`routine:api.edition_seal(uuid,uuid,uuid,jsonb)`](routine-api-edition-seal-23178b7473.md), [`routine:api.evidence_suppress(uuid,uuid,text)`](routine-api-evidence-suppress-b2b4c9aef6.md), [`routine:api.preparation_inputs(uuid,uuid,integer,integer)`](routine-api-preparation-inputs-f76accfb95.md), [`routine:api.preparation_link(uuid,uuid,bigint,uuid)`](routine-api-preparation-link-af6eb61a1a.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:api.retention_plan()`](routine-api-retention-plan-23caf2afc4.md), [`routine:preparation.require_acquisition(uuid,uuid,boolean)`](routine-preparation-require-acquisition-8f0b7afef8.md), [`routine:sources.assert_evidence(uuid,uuid,boolean)`](routine-sources-assert-evidence-51b3cf9477.md), [`routine:sources.available(uuid)`](routine-sources-available-93ca378010.md), [`routine:sources.describe_object(uuid,uuid)`](routine-sources-describe-object-f4d5269cad.md), [`routine:sources.record_revocation()`](routine-sources-record-revocation-4e97501501.md)
- Target of references (catalogue) · [`constraint:preparation.acquisition_links.acquisition_links_acquisition_id_fkey`](table-preparation-acquisition-links.md), [`constraint:sources.cm_aliases.cm_aliases_acquisition_id_fkey`](table-sources-cm-aliases.md), [`constraint:sources.extractions.extractions_source_id_acquisition_id_fkey`](table-sources-extractions.md), [`constraint:sources.suppressions.suppressions_acquisition_id_fkey`](table-sources-suppressions.md), [`constraint:sources.uses.uses_acquisition_id_fkey`](table-sources-uses.md)
- Target of writes (inferred) · [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md)
