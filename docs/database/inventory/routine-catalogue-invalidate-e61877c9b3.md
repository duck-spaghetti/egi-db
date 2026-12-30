# catalogue.invalidate(uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Advance the affected catalogue generation and any applicable global visibility state.

**routine** · internal · `010_moderation`

`(cid uuid, policy boolean) → void`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Mentions (inferred) · [`table:catalogue.public_state`](table-catalogue-public-state.md)
- Target of calls (inferred) · [`routine:api.contact_protect(uuid,uuid,uuid,uuid,bigint,text)`](routine-api-contact-protect-b80f4e4d2d.md), [`routine:api.contact_resolve(uuid,uuid,bigint,text)`](routine-api-contact-resolve-5df165da48.md), [`routine:api.intake_setting(uuid,boolean,text)`](routine-api-intake-setting-55225c5d63.md), [`routine:api.reinstate_listing(uuid,uuid,text)`](routine-api-reinstate-listing-2959fe6530.md), [`routine:api.release_activate(uuid,uuid,uuid,uuid,text)`](routine-api-release-activate-7485daf38e.md), [`routine:api.visibility_set(uuid,text,uuid,boolean,bigint,text)`](routine-api-visibility-set-2d9d6ad222.md), [`routine:api.visitor_configure(uuid,bigint,jsonb,text)`](routine-api-visitor-configure-b274a0477b.md), [`routine:catalogue.record_withdrawal()`](routine-catalogue-record-withdrawal-2651de1870.md)
- Writes (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.public_state`](table-catalogue-public-state.md)
