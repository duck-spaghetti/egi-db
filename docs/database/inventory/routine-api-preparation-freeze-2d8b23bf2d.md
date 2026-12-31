# api.preparation_freeze(uuid,uuid,bigint,text,uuid[])

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Pin the requested working versions, including non-service items.

**routine** · installed, consumer migration planned · `007_preparation`

`(p_preparation uuid, p_request uuid, p_expected bigint, p_reason text, p_pins uuid[] DEFAULT NULL::uuid[]) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_importer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Freeze once per request and expected revision. A stale revision raises 40001. A later working edit leaves this selection unchanged.

### Example

```sql
SELECT * FROM api.preparation_freeze(:preparation,:request,:revision,'Checked selection');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/10-moderation.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.requests`](table-preparation-requests.md)
- Write · [`table:preparation.requests`](table-preparation-requests.md)

## Connections

- Calls (inferred) · [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.remember(uuid,uuid,uuid,text,jsonb,jsonb)`](routine-preparation-remember-174abfce36.md), [`routine:preparation.replayed(uuid,uuid,uuid,text,jsonb)`](routine-preparation-replayed-bbf173ab35.md)
- Reads (inferred) · [`table:preparation.preparations`](table-preparation-preparations.md)
