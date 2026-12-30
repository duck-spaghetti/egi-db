# api.evidence_finish(uuid,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Verify a committed intent against an object descriptor and seal its receipt.

**routine** · planned · `004_sources`

`(p_operation uuid, p_descriptor jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_writer EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:sources.add_location(uuid,jsonb,boolean)`](routine-sources-add-location-9171c3c262.md), [`routine:sources.own_intent(uuid,boolean)`](routine-sources-own-intent-45dea2b64b.md), [`routine:sources.validate_descriptor(jsonb)`](routine-sources-validate-descriptor-5a7bc55c50.md)
- Mentions (inferred) · [`table:sources.intents`](table-sources-intents.md)
- Reads (inferred) · [`table:sources.contents`](table-sources-contents.md), [`table:sources.resources`](table-sources-resources.md)
- Writes (inferred) · [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.contents`](table-sources-contents.md), [`table:sources.extractions`](table-sources-extractions.md), [`table:sources.intents`](table-sources-intents.md), [`table:sources.resources`](table-sources-resources.md)
