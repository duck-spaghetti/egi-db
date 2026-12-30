# sources.cm_aliases

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

Immutable historical archive mapping to an acquisition and optional extraction.

**table** · internal · `004_sources`

Owner `egi_core_owner` · egi_core_owner DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE

## Lifetime and privacy

Originals follow scoped retention and suppression rules. Backups and live uses fence deletion.

Treat receipts, paths, original bytes and independent registry data as private. Check the exact source grant.

## Fields

| Column | Type | Nullable | Default or identity | Meaning |
| --- | --- | --- | --- | --- |
| `archive` | `text` | no |  | Legacy archive identifier. |
| `source_key` | `text` | no |  | Producer identity preserved as opaque text. |
| `acquisition_id` | `uuid` | no |  | Exact observation of an original, independent of byte identity. |
| `extraction_id` | `uuid` | yes |  | One immutable derived output. Omission selects the original where supported. |

## Keys and rules

- `cm_aliases_acquisition_id_extraction_id_fkey` · `FOREIGN KEY (acquisition_id, extraction_id) REFERENCES sources.extractions(acquisition_id, extraction_id)`
  - 0..many children to 0..1 parent · [`table:sources.extractions`](table-sources-extractions.md)
- `cm_aliases_acquisition_id_fkey` · `FOREIGN KEY (acquisition_id) REFERENCES sources.acquisitions(acquisition_id)`
  - 0..many children to 1 parent · [`table:sources.acquisitions`](table-sources-acquisitions.md)
- `cm_aliases_archive_check` · `CHECK (access.has_text(archive))`
- `cm_aliases_pkey` · `PRIMARY KEY (archive, source_key)`
- `cm_aliases_source_key_check` · `CHECK (access.has_text(source_key))`
- `cm_aliases_pkey` · `CREATE UNIQUE INDEX cm_aliases_pkey ON sources.cm_aliases USING btree (archive, source_key)`
- `immutable` · `CREATE TRIGGER immutable BEFORE DELETE OR UPDATE ON sources.cm_aliases FOR EACH ROW EXECUTE FUNCTION access.immutable()`
  - [`routine:access.immutable()`](routine-access-immutable-9af70e72ec.md)

## API readers and writers

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`routine:api.evidence_alias(uuid,text,text,uuid,uuid)`](routine-api-evidence-alias-eee18ecdfd.md)
- Write · [`routine:api.evidence_alias(uuid,text,text,uuid,uuid)`](routine-api-evidence-alias-eee18ecdfd.md)

## Connections

- Target of mentions (inferred) · [`routine:api.evidence_alias(uuid,text,text,uuid,uuid)`](routine-api-evidence-alias-eee18ecdfd.md)
- Target of reads (inferred) · [`routine:api.evidence_alias(uuid,text,text,uuid,uuid)`](routine-api-evidence-alias-eee18ecdfd.md)
- Target of writes (inferred) · [`routine:api.evidence_alias(uuid,text,text,uuid,uuid)`](routine-api-evidence-alias-eee18ecdfd.md)
