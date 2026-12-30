# api.evidence_step(uuid,text,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Record extraction start or an authorized safe failure.

**routine** · installed, consumer migration planned · `004_sources`

`(p_operation uuid, p_state text, p_code text DEFAULT NULL::text) → text`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_writer EXECUTE

## Caller contract

Connect through `egi_evidence_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

Use safe failure codes and the permitted lifecycle. Retry a failed extraction with a fresh request while preserving its original.

### Example

```sql
SELECT * FROM api.evidence_step(:operation,'failed','parsing');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/04-sources.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.intents`](table-sources-intents.md), [`table:sources.suppressions`](table-sources-suppressions.md)
- Write · [`table:sources.intents`](table-sources-intents.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:sources.own_intent(uuid,boolean)`](routine-sources-own-intent-45dea2b64b.md)
- Mentions (inferred) · [`table:sources.intents`](table-sources-intents.md)
- Writes (inferred) · [`table:sources.intents`](table-sources-intents.md)
