# api.evidence_alias(uuid,text,text,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Resolve a historical reference or pin it exactly once.

**routine** · installed, consumer migration planned · `004_sources`

`(p_source uuid, p_archive text, p_key text, p_acquisition uuid DEFAULT NULL::uuid, p_extraction uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_writer EXECUTE

## Caller contract

Connect through `egi_evidence_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

Pin a stable historical address with manage permission. Omit both optional targets to resolve it. A lookup never grants access to suppressed bytes.

### Example

```sql
SELECT * FROM api.evidence_alias(:source,'CM',:archive_key,:acquisition,:extraction);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/04-sources.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.cm_aliases`](table-sources-cm-aliases.md), [`table:sources.suppressions`](table-sources-suppressions.md)
- Write · [`table:sources.cm_aliases`](table-sources-cm-aliases.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:sources.assert_evidence(uuid,uuid,boolean)`](routine-sources-assert-evidence-51b3cf9477.md)
- Mentions (inferred) · [`table:sources.cm_aliases`](table-sources-cm-aliases.md)
- Reads (inferred) · [`table:sources.cm_aliases`](table-sources-cm-aliases.md)
- Writes (inferred) · [`table:sources.cm_aliases`](table-sources-cm-aliases.md)
