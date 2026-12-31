# api.evidence_begin(uuid,uuid,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Reserve a retryable acquisition or extraction intent before I/O.

**routine** · installed, consumer migration planned · `004_sources` → `019_editorial_lineage`

`(p_source uuid, p_request uuid, p_body jsonb) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_writer EXECUTE

## Caller contract

Connect through `egi_evidence_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

Commit the intent before uploading. The same key and metadata return the intent. A changed body raises 40001.

### Example

```sql
SELECT * FROM api.evidence_begin(:source,:request,:original_metadata);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/04-sources.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.intents`](table-sources-intents.md), [`table:sources.suppressions`](table-sources-suppressions.md)
- Write · [`table:sources.intents`](table-sources-intents.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:access.visible_text(text)`](routine-access-visible-text-c2fcc3ece2.md), [`routine:sources.assert_evidence(uuid,uuid,boolean)`](routine-sources-assert-evidence-51b3cf9477.md)
- Mentions (inferred) · [`table:sources.intents`](table-sources-intents.md)
- Reads (inferred) · [`table:sources.intents`](table-sources-intents.md)
- Writes (inferred) · [`table:sources.intents`](table-sources-intents.md)
