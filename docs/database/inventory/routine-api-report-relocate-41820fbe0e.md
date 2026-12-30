# api.report_relocate(uuid,uuid,bigint,double precision,double precision,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Recompute every destination while retaining the original assignment history.

**routine** · installed, consumer migration planned · `010_moderation`

`(p_scope uuid, p_report uuid, p_expected bigint, p_lon double precision, p_lat double precision, p_reason text) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Recompute all destinations from the new point. Only the current receipt version may change assignments. Refresh after a conflict.

### Example

```sql
SELECT * FROM api.report_relocate(:catalogue,:report,:revision,13.2,41.9,'Correct point');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/10-moderation.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.intake_settings`](table-catalogue-intake-settings.md), [`table:catalogue.reports`](table-catalogue-reports.md), [`table:catalogue.territories`](table-catalogue-territories.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:geo.territory_revisions`](table-geo-territory-revisions.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
- Write · [`table:catalogue.assignments`](table-catalogue-assignments.md), [`table:catalogue.decisions`](table-catalogue-decisions.md), [`table:catalogue.reports`](table-catalogue-reports.md)

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:catalogue.report_access(uuid,uuid,boolean)`](routine-catalogue-report-access-1abb09a723.md), [`routine:catalogue.report_log(catalogue.reports,uuid,uuid,text,text,jsonb)`](routine-catalogue-report-log-6e2a8e7c6e.md), [`routine:catalogue.route(catalogue.reports)`](routine-catalogue-route-dbf2a1f2be.md), [`routine:geo.point(double precision,double precision)`](routine-geo-point-6920b1f57e.md)
- Mentions (inferred) · [`table:catalogue.reports`](table-catalogue-reports.md)
- Writes (inferred) · [`table:catalogue.reports`](table-catalogue-reports.md)
