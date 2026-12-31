# api.source_admit(uuid,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Record the first authorized publication admission for this origin.

**routine** · installed, consumer migration planned · `004_sources`

`(p_source uuid, p_reason text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Administrator approval is independent of registration. The first decision is immutable. Verify that decision before attempting a retry.

### Example

```sql
SELECT * FROM api.source_admit(:source,'Reviewed licence and provenance');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/04-sources.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:access.source_admissions`](table-access-source-admissions.md), [`table:sources.registry`](table-sources-registry.md)
- Write · [`table:access.source_admissions`](table-access-source-admissions.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.require_admin()`](routine-access-require-admin-195cb18206.md)
- Reads (inferred) · [`table:access.source_admissions`](table-access-source-admissions.md), [`table:sources.registry`](table-sources-registry.md)
- Writes (inferred) · [`table:access.source_admissions`](table-access-source-admissions.md)
