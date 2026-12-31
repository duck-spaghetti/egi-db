# sources.add_location(uuid,jsonb,boolean)

[Home](../../README.md) · [Domain](../../domains/sources.md) · [Contract](../../contracts/sources.md) · [Index](inventory-sources.md)

Verify the content identity and retain a storage descriptor, preserving physical recovery history.

**routine** · internal · `004_sources`

`(content uuid, descriptor jsonb, restored boolean) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:sources.validate_descriptor(jsonb)`](routine-sources-validate-descriptor-5a7bc55c50.md)
- Reads (inferred) · [`table:sources.contents`](table-sources-contents.md), [`table:sources.storage_locations`](table-sources-storage-locations.md)
- Target of calls (inferred) · [`routine:api.evidence_finish(uuid,jsonb)`](routine-api-evidence-finish-2a7105103c.md), [`routine:api.restore_open(uuid,jsonb,text,jsonb,jsonb)`](routine-api-restore-open-0f2f0631f4.md), [`routine:api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)`](routine-api-visitor-admit-f43ee4b863.md)
- Writes (inferred) · [`table:sources.storage_locations`](table-sources-storage-locations.md)
