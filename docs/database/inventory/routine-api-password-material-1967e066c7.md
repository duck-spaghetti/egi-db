# api.password_material(text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Return verification material for an active account to the trusted authentication broker.

**routine** · installed, consumer migration planned · `002_access`

`(login text) → TABLE(account_id uuid, role text, password_hash text, totp_secret text)`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_session_broker EXECUTE

## Caller contract

Connect through `egi_session_broker`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.

Broker only. Missing or disabled accounts yield no usable credentials. Keep returned verification material inside the broker.

### Example

```sql
SELECT * FROM api.password_material(:login);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/02-access.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.identities`](table-access-identities.md), [`table:access.restore_gate`](table-access-restore-gate.md)

## Connections

- Calls (inferred) · [`routine:access.member(name)`](routine-access-member-f0f663bfba.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.identities`](table-access-identities.md)
