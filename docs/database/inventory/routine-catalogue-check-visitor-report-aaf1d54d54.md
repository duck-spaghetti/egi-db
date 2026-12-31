# catalogue.check_visitor_report()

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Enforce intake policy on both direct and tracked visitor reports.

**routine** · internal · `016_visitor_contributions`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:catalogue.visitor_limits(uuid,text)`](routine-catalogue-visitor-limits-0e373b1c2b.md)
- Target of invokes (catalogue) · [`trigger:catalogue.reports.visitor_limits`](table-catalogue-reports.md)
