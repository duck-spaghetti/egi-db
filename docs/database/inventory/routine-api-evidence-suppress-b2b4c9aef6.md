# api.evidence_suppress(uuid,uuid,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Block use of an acquisition without erasing any retained bytes.

**routine** · installed, consumer migration planned · `004_sources`

`(p_source uuid, p_acquisition uuid, p_reason text) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_evidence_writer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_evidence_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. If the [registry protocol](../../contracts/sources.md) applies, mark the secondary pending, begin the fence in this transaction and reconcile after commit.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Suppress one observation under its managing authority. Preserve the bytes and the loss event. A missing required fence raises 55000.

### Example

```sql
SELECT * FROM api.evidence_suppress(:source,:acquisition,'Retained privacy decision');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/04-sources.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)
- Write · [`table:sources.registry_events`](table-sources-registry-events.md), [`table:sources.suppressions`](table-sources-suppressions.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md)
- Reads (inferred) · [`table:sources.acquisitions`](table-sources-acquisitions.md)
- Writes (inferred) · [`table:sources.suppressions`](table-sources-suppressions.md)
