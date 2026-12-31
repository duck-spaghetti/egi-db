# catalogue.route_new()

[Home](../../README.md) · [Domain](../../domains/catalogue.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-catalogue.md)

Establish the initial destinations of a submitted report.

**routine** · internal · `010_moderation`

`() → trigger`

plpgsql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:catalogue.route(catalogue.reports)`](routine-catalogue-route-dbf2a1f2be.md)
- Target of invokes (catalogue) · [`trigger:catalogue.reports.route_report`](table-catalogue-reports.md)
