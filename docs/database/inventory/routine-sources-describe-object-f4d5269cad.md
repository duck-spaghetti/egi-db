# sources.describe_object(uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

Resolve a verified descriptor for the exact original or extraction.

**routine** · internal · `004_sources`

`(acquisition uuid, extraction uuid) → jsonb`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:sources.available(uuid)`](routine-sources-available-93ca378010.md)
- Mentions (inferred) · [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.extractions`](table-sources-extractions.md)
- Reads (inferred) · [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.contents`](table-sources-contents.md), [`table:sources.extractions`](table-sources-extractions.md), [`table:sources.storage_locations`](table-sources-storage-locations.md)
- Target of calls (inferred) · [`routine:api.evidence_read(uuid,uuid,uuid)`](routine-api-evidence-read-c0a4223164.md), [`routine:api.preparation_ingest(uuid,uuid,uuid,uuid,uuid,bytea,jsonb)`](routine-api-preparation-ingest-857755a211.md), [`routine:api.preparation_original(uuid,uuid,uuid)`](routine-api-preparation-original-aef746e67f.md), [`routine:api.visitor_evidence(uuid,uuid)`](routine-api-visitor-evidence-b5805c9518.md)
