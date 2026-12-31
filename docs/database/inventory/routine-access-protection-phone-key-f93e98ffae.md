# access.protection_phone_key(text)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Derive a single comparable telephone key for restriction checks.

**routine** · internal · `002_access`

`(value text) → text`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.protection_phone_text(text)`](routine-access-protection-phone-text-e1b69d811d.md)
- Target of calls (inferred) · [`routine:access.protection_phone_keys(text)`](routine-access-protection-phone-keys-a8d5a5bb0d.md), [`routine:catalogue.compare(uuid,jsonb)`](routine-catalogue-compare-01ee8a08ae.md)
