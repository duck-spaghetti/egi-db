# api.evidence_use(uuid,uuid,text,text,boolean)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Place or release an operational use or retention hold.

**routine** · installed, consumer migration planned · `004_sources`

`(p_source uuid, p_acquisition uuid, p_kind text, p_ref text, p_release boolean DEFAULT false) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_writer EXECUTE

## Caller contract

Connect through `egi_evidence_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

One active use per kind and reference. Supply true as the last argument to release it. Recheck retention after the change.

### Example

```sql
SELECT * FROM api.evidence_use(:source,:acquisition,'hold','case-1');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/04-sources.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.suppressions`](table-sources-suppressions.md)
- Write · [`table:sources.uses`](table-sources-uses.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:sources.assert_evidence(uuid,uuid,boolean)`](routine-sources-assert-evidence-51b3cf9477.md)
- Writes (inferred) · [`table:sources.uses`](table-sources-uses.md)
