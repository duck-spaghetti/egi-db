# catalogue.contact_visible(uuid,uuid,text,text,text)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Check current protection across every linked identity before returning a contact.

**routine** · internal · `011_publication`

`(cid uuid, lid uuid, channel text, val text, label text) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.contact_allowed(uuid,uuid,text,text,text)`](routine-access-contact-allowed-a413e106d0.md), [`routine:catalogue.identity_group(uuid,uuid)`](routine-catalogue-identity-group-dda051f2c0.md)
- Reads (inferred) · [`table:access.contact_protections`](table-access-contact-protections.md)
- Target of calls (inferred) · [`routine:catalogue.contacts(jsonb,uuid,uuid,uuid,boolean)`](routine-catalogue-contacts-1bd7eba4db.md), [`routine:catalogue.trial_allowed(uuid,uuid,text,text,text)`](routine-catalogue-trial-allowed-fd3e6760b5.md)
