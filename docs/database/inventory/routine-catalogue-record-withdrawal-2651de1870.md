# catalogue.record_withdrawal()

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Keep withdrawal decisions effective when a later adoption changes working membership.

**routine** · internal · `010_moderation`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:catalogue.invalidate(uuid,boolean)`](routine-catalogue-invalidate-e61877c9b3.md)
- Mentions (inferred) · [`table:catalogue.exclusions`](table-catalogue-exclusions.md)
- Reads (inferred) · [`table:catalogue.exclusions`](table-catalogue-exclusions.md)
- Target of invokes (catalogue) · [`trigger:catalogue.listings.apply_withdrawal`](table-catalogue-listings.md)
- Writes (inferred) · [`table:catalogue.moderation_withdrawals`](table-catalogue-moderation-withdrawals.md)
