# catalogue.trial_allowed(uuid,uuid,text,text,text)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/readers.md) · [Index](inventory-catalogue.md)

Apply contact restrictions to the support of an unpublished preparation item.

**routine** · internal · `012_readers`

`(cid uuid, item uuid, channel text DEFAULT NULL::text, val text DEFAULT NULL::text, label text DEFAULT NULL::text) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:catalogue.contact_visible(uuid,uuid,text,text,text)`](routine-catalogue-contact-visible-b476830dde.md), [`routine:catalogue.visible(uuid,uuid)`](routine-catalogue-visible-b68977b35b.md)
- Reads (inferred) · [`table:catalogue.listing_versions`](table-catalogue-listing-versions.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.support`](table-catalogue-support.md)
- Target of calls (inferred) · [`routine:catalogue.contacts(jsonb,uuid,uuid,uuid,boolean)`](routine-catalogue-contacts-1bd7eba4db.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md)
