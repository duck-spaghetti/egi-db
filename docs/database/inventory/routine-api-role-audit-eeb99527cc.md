# api.role_audit()

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/operations.md) · [Index](inventory-api.md)

Identify indirect mixed or privileged logins and unintended relation grants.

**routine** · installed, consumer migration planned · `013_operations`

`() → TABLE(principal name, issue text)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_maintenance EXECUTE

## Caller contract

Connect through `egi_maintenance`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.

An empty set is expected. Investigate every mixed or unbound login and unintended grant. Recheck after any operator correction.

### Example

```sql
SELECT * FROM api.role_audit();
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/13-operations.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md)

## Connections

- Calls (inferred) · [`routine:access.audit_roles()`](routine-access-audit-roles-51239e5237.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md)
