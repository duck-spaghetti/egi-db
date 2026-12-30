# api.accept_invitation(text,text,text,text,text,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Consume one invitation and bind the selected sign-in method.

**routine** · installed, consumer migration planned · `002_access`

`(token_hash text, method text, secret text, issuer text, subject text, totp_secret text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_session_broker EXECUTE

## Caller contract

Connect through `egi_session_broker`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

Consumes one active invitation. A reused or expired hash fails with 42501. Look up the resulting account before a new invitation.

### Example

```sql
SELECT * FROM api.accept_invitation(:invitation_hash,'oidc',NULL,:issuer,:subject,NULL);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/actors.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.invitations`](table-access-invitations.md), [`table:access.restore_gate`](table-access-restore-gate.md)
- Write · [`table:access.accounts`](table-access-accounts.md), [`table:access.events`](table-access-events.md), [`table:access.identities`](table-access-identities.md), [`table:access.invitations`](table-access-invitations.md), [`table:access.sessions`](table-access-sessions.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md)
- Mentions (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.invitations`](table-access-invitations.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.invitations`](table-access-invitations.md)
- Writes (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.events`](table-access-events.md), [`table:access.identities`](table-access-identities.md), [`table:access.invitations`](table-access-invitations.md), [`table:access.sessions`](table-access-sessions.md)
