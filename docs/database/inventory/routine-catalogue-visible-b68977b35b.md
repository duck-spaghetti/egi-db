# catalogue.visible(uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/publication.md) · [Index](inventory-catalogue.md)

Internal operation under the domain owner

**routine** · internal · `011_publication`

`(cid uuid, lid uuid) → boolean`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.hidden(uuid,text,uuid)`](routine-access-hidden-c06bf960ff.md), [`routine:catalogue.identity_group(uuid,uuid)`](routine-catalogue-identity-group-dda051f2c0.md)
- Reads (inferred) · [`table:access.visibility_policies`](table-access-visibility-policies.md), [`table:catalogue.moderation_withdrawals`](table-catalogue-moderation-withdrawals.md)
- Target of calls (inferred) · [`routine:api.contributions(uuid,uuid,uuid,integer,integer)`](routine-api-contributions-d596488500.md), [`routine:catalogue.pick(jsonb,uuid,jsonb,integer,integer)`](routine-catalogue-pick-cdbf4f7bc2.md), [`routine:catalogue.trial_allowed(uuid,uuid,text,text,text)`](routine-catalogue-trial-allowed-fd3e6760b5.md)
