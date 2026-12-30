# api.contact_resolve(uuid,uuid,bigint,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/publication.md) · [Index](inventory-api.md)

Lift one precise hold without affecting newer or independent protections.

**routine** · planned · `011_publication`

`(p_catalogue uuid, p_protection uuid, p_expected bigint, p_reason text) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.invalidate(uuid,boolean)`](routine-catalogue-invalidate-e61877c9b3.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md)
- Reads (inferred) · [`table:access.contact_protection_scopes`](table-access-contact-protection-scopes.md), [`table:access.contact_protections`](table-access-contact-protections.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md)
- Writes (inferred) · [`table:access.contact_protection_resolutions`](table-access-contact-protection-resolutions.md)
