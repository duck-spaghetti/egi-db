# api.verify_session(text,text,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Verify a bearer digest, refresh idle expiry and bind one actor and purpose to this transaction.

**routine** · installed, consumer migration planned · `002_access`

`(p_token_hash text, p_purpose text, p_resource uuid DEFAULT NULL::uuid, p_item uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Verify once in this transaction. Use `READ COMMITTED` for writes. An editor’s read binding also writes private request state, so use a writable `REPEATABLE READ` transaction for projections.

Bind once before editor operations. Expired tokens and a second binding in the same transaction fail with 42501. A retry needs a new transaction.

### Example

```sql
SELECT * FROM api.verify_session(:token_hash,'read');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/04-sources.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md)
- Write · [`table:access.request_actors`](table-access-request-actors.md), [`table:access.sessions`](table-access-sessions.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md)
- Mentions (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.sessions`](table-access-sessions.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.sessions`](table-access-sessions.md)
- Writes (inferred) · [`table:access.request_actors`](table-access-request-actors.md), [`table:access.sessions`](table-access-sessions.md)
