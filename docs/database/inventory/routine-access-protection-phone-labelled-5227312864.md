# access.protection_phone_labelled(text,text)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Determine whether the channel or label marks a contact as phone-like.

**routine** · internal · `002_access`

`(value text, label text) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.protection_phone_whitespace(text)`](routine-access-protection-phone-whitespace-4bf68aed31.md)
- Target of calls (inferred) · [`routine:access.protection_contact_keys(text,text,text)`](routine-access-protection-contact-keys-f3524a7337.md), [`routine:access.protection_phone_uncertain(text,text,text)`](routine-access-protection-phone-uncertain-46382e6c7e.md)
