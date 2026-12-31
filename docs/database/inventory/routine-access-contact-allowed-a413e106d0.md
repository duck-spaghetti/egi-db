# access.contact_allowed(uuid,uuid,text,text,text)

[Home](../../README.md) · [Domain](../../domains/access.md) · [Contract](../../contracts/access.md) · [Index](inventory-access.md)

Apply unresolved contact restrictions for this catalogue and listing.

**routine** · internal · `002_access`

`(catalogue uuid, subject uuid, channel text, val text, label text) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.protection_contact_keys(text,text,text)`](routine-access-protection-contact-keys-f3524a7337.md), [`routine:access.protection_phone_uncertain(text,text,text)`](routine-access-protection-phone-uncertain-46382e6c7e.md)
- Reads (inferred) · [`table:access.contact_protection_resolutions`](table-access-contact-protection-resolutions.md), [`table:access.contact_protection_scopes`](table-access-contact-protection-scopes.md), [`table:access.contact_protections`](table-access-contact-protections.md)
- Target of calls (inferred) · [`routine:catalogue.contact_visible(uuid,uuid,text,text,text)`](routine-catalogue-contact-visible-b476830dde.md)
