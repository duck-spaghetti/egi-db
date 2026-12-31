# access.protection_contact_keys(text,text,text)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Derive the protection keys for a contact while preserving ambiguity about phone-like text.

**routine** · internal · `002_access`

`(channel text, value text, label text) → text[]`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.protection_phone_keys(text)`](routine-access-protection-phone-keys-a8d5a5bb0d.md), [`routine:access.protection_phone_labelled(text,text)`](routine-access-protection-phone-labelled-5227312864.md), [`routine:access.protection_phone_text(text)`](routine-access-protection-phone-text-e1b69d811d.md)
- Target of calls (inferred) · [`routine:access.contact_allowed(uuid,uuid,text,text,text)`](routine-access-contact-allowed-a413e106d0.md), [`routine:access.protection_phone_uncertain(text,text,text)`](routine-access-protection-phone-uncertain-46382e6c7e.md), [`routine:api.contact_protect(uuid,uuid,uuid,uuid,bigint,text)`](routine-api-contact-protect-b80f4e4d2d.md)
