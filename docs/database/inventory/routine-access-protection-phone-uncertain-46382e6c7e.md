# access.protection_phone_uncertain(text,text,text)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Flag telephone identities whose possible alternatives cannot be determined safely.

**routine** · internal · `002_access`

`(channel text, value text, label text DEFAULT NULL::text) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.protection_contact_keys(text,text,text)`](routine-access-protection-contact-keys-f3524a7337.md), [`routine:access.protection_phone_labelled(text,text)`](routine-access-protection-phone-labelled-5227312864.md), [`routine:access.protection_phone_text(text)`](routine-access-protection-phone-text-e1b69d811d.md)
- Target of calls (inferred) · [`routine:access.contact_allowed(uuid,uuid,text,text,text)`](routine-access-contact-allowed-a413e106d0.md)
