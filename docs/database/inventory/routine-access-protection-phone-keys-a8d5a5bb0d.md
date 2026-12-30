# access.protection_phone_keys(text)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Recognize complete numbers and abbreviated alternatives for contact suppression.

**routine** · internal · `002_access`

`(value text) → text[]`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.protection_phone_key(text)`](routine-access-protection-phone-key-f93e98ffae.md), [`routine:access.protection_phone_text(text)`](routine-access-protection-phone-text-e1b69d811d.md)
- Target of calls (inferred) · [`routine:access.protection_contact_keys(text,text,text)`](routine-access-protection-contact-keys-f3524a7337.md)
