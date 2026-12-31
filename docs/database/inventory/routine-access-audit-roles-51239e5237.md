# access.audit_roles()

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/operations.md) · [Index](inventory-access.md)

Identify unexpected memberships, unbound actors and direct private relation access.

**routine** · internal · `013_operations`

`() → TABLE(principal name, issue text)`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.login_group(name,oid)`](routine-access-login-group-400e97d789.md)
- Reads (inferred) · [`table:access.actors`](table-access-actors.md)
- Target of calls (inferred) · [`routine:api.role_audit()`](routine-api-role-audit-eeb99527cc.md)
