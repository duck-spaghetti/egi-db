# api.open_session(uuid,text,text,boolean)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Record the broker authentication result with a fresh token digest.

**routine** · installed, consumer migration planned · `002_access`

`(account uuid, token_hash text, method text, second_factor boolean) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_session_broker EXECUTE

## Caller contract

Connect through `egi_session_broker`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

Create a fresh token only after credential and factor verification. A disabled account or missing required second factor fails with 42501.

### Example

```sql
SELECT * FROM api.open_session(:account,:token_hash,'password',true);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/actors.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.identities`](table-access-identities.md), [`table:access.restore_gate`](table-access-restore-gate.md)
- Write · [`table:access.events`](table-access-events.md), [`table:access.sessions`](table-access-sessions.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md)
- Mentions (inferred) · [`table:access.accounts`](table-access-accounts.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.identities`](table-access-identities.md)
- Writes (inferred) · [`table:access.events`](table-access-events.md), [`table:access.sessions`](table-access-sessions.md)
