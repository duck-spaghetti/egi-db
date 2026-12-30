# catalogue.identity_group(uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Internal operation under the domain owner

**routine** · internal · `011_publication`

`(cid uuid, lid uuid) → TABLE(subject_id uuid)`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Reads (inferred) · [`table:catalogue.identity_aliases`](table-catalogue-identity-aliases.md)
- Target of calls (inferred) · [`routine:catalogue.contact_visible(uuid,uuid,text,text,text)`](routine-catalogue-contact-visible-b476830dde.md), [`routine:catalogue.visible(uuid,uuid)`](routine-catalogue-visible-b68977b35b.md)
