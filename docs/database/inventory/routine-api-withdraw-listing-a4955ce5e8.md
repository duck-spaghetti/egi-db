# api.withdraw_listing(uuid,uuid,uuid,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Remove a listing from selection and immediately prevent public reuse.

**routine** · planned · `010_moderation`

`(p_catalogue uuid, p_listing uuid, p_version uuid, p_reason text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.install_group(uuid,uuid,uuid,uuid,uuid[],uuid[],text)`](routine-catalogue-install-group-1f2b69d619.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md), [`routine:catalogue.refresh_requests(uuid)`](routine-catalogue-refresh-requests-3e1608131c.md)
- Reads (inferred) · [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.moderation_withdrawals`](table-catalogue-moderation-withdrawals.md)
