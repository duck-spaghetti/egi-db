# api.role_audit()

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/operations.md) · [Index](inventory-api.md)

Identify indirect mixed or privileged logins and unintended relation grants.

**routine** · planned · `013_operations`

`() → TABLE(principal name, issue text)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_maintenance EXECUTE

## Connections

- Calls (inferred) · [`routine:access.audit_roles()`](routine-access-audit-roles-51239e5237.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md)
