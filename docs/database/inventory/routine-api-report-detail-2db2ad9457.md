# api.report_detail(uuid,uuid,boolean)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Read a receipt, entries and decisions. Submitter data requires separate authority.

**routine** · installed, consumer migration planned · `010_moderation`

`(p_scope uuid, p_report uuid, p_contact boolean DEFAULT false) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Moderation access is checked separately from evidence access. Request contacts explicitly only when authorized. Expired contact details are unavailable.

### Example

```sql
SELECT * FROM api.report_detail(:scope,:report,false);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/11-publication.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:catalogue.assignments`](table-catalogue-assignments.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.decisions`](table-catalogue-decisions.md), [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.reports`](table-catalogue-reports.md), [`table:catalogue.submissions`](table-catalogue-submissions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.sync_versions`](table-preparation-sync-versions.md)

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:catalogue.report_access(uuid,uuid,boolean)`](routine-catalogue-report-access-1abb09a723.md), [`routine:preparation.live(uuid)`](routine-preparation-live-817b6653a9.md)
- Mentions (inferred) · [`table:catalogue.reports`](table-catalogue-reports.md)
- Reads (inferred) · [`table:catalogue.assignments`](table-catalogue-assignments.md), [`table:catalogue.decisions`](table-catalogue-decisions.md), [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.submissions`](table-catalogue-submissions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.sync_versions`](table-preparation-sync-versions.md)
