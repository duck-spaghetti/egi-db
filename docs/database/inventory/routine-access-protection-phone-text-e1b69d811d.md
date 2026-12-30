# access.protection_phone_text(text)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Prepare telephone text for conservative comparison without changing the saved contact.

**routine** · internal · `002_access`

`(value text) → text`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.protection_phone_whitespace(text)`](routine-access-protection-phone-whitespace-4bf68aed31.md)
- Target of calls (inferred) · [`routine:access.protection_contact_keys(text,text,text)`](routine-access-protection-contact-keys-f3524a7337.md), [`routine:access.protection_phone_key(text)`](routine-access-protection-phone-key-f93e98ffae.md), [`routine:access.protection_phone_keys(text)`](routine-access-protection-phone-keys-a8d5a5bb0d.md), [`routine:access.protection_phone_uncertain(text,text,text)`](routine-access-protection-phone-uncertain-46382e6c7e.md)
