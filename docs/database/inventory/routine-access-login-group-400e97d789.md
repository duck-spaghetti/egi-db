# access.login_group(name,oid)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Return the single direct inherited group of an unprivileged login. Mixed roles have no effective identity.

**routine** · internal · `002_access`

`(login name, original oid DEFAULT NULL::oid) → name`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Target of calls (inferred) · [`routine:access.audit_roles()`](routine-access-audit-roles-51239e5237.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:access.register_machine(name,text)`](routine-access-register-machine-9d71708590.md), [`routine:api.adapter_baseline()`](routine-api-adapter-baseline-ddfd4492ab.md), [`routine:sources.recovery_identity()`](routine-sources-recovery-identity-35d3139762.md)
