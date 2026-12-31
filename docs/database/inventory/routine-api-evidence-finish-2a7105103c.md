# api.evidence_finish(uuid,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Verify a committed intent against an object descriptor and seal its receipt.

**routine** · installed, consumer migration planned · `004_sources` → `018_editorial_safeguards`

`(p_operation uuid, p_descriptor jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_writer EXECUTE

## Caller contract

Connect through `egi_evidence_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

Use a separately committed intent. Identical receipts are replayable. A digest or size mismatch raises 22000 and leaves no usable receipt.

### Example

```sql
SELECT * FROM api.evidence_finish(:operation,:verified_descriptor);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/04-sources.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.contents`](table-sources-contents.md), [`table:sources.intents`](table-sources-intents.md), [`table:sources.resources`](table-sources-resources.md), [`table:sources.storage_locations`](table-sources-storage-locations.md), [`table:sources.suppressions`](table-sources-suppressions.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
- Write · [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.contents`](table-sources-contents.md), [`table:sources.extractions`](table-sources-extractions.md), [`table:sources.intents`](table-sources-intents.md), [`table:sources.resources`](table-sources-resources.md), [`table:sources.storage_locations`](table-sources-storage-locations.md)

## Connections

- Calls (inferred) · [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:sources.add_location(uuid,jsonb,boolean)`](routine-sources-add-location-9171c3c262.md), [`routine:sources.own_intent(uuid,boolean)`](routine-sources-own-intent-45dea2b64b.md), [`routine:sources.try_registry(boolean)`](routine-sources-try-registry-10286ff403.md), [`routine:sources.validate_descriptor(jsonb)`](routine-sources-validate-descriptor-5a7bc55c50.md)
- Mentions (inferred) · [`table:sources.intents`](table-sources-intents.md)
- Reads (inferred) · [`table:sources.contents`](table-sources-contents.md), [`table:sources.resources`](table-sources-resources.md)
- Writes (inferred) · [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.contents`](table-sources-contents.md), [`table:sources.extractions`](table-sources-extractions.md), [`table:sources.intents`](table-sources-intents.md), [`table:sources.resources`](table-sources-resources.md)
