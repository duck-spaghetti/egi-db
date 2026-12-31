# api.automation_grant(uuid,uuid,uuid,uuid,text,boolean,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-api.md)

Version a source, actor, operation and area authorization for clean changes.

**routine** · installed, consumer migration planned · `009_catalogue`

`(p_catalogue uuid, p_source uuid, p_actor uuid, p_area uuid, p_operation text, p_enabled boolean, p_reason text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

An administrator delegates one operation to an explicit actor and source. Approval and publication require separate permission. Inspect current policy before repeating.

### Example

```sql
SELECT * FROM api.automation_grant(:catalogue,:source,:machine,NULL,'adopt',true,'Approved direct feed');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/12-journey.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.automation_policies`](table-access-automation-policies.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:access.source_admissions`](table-access-source-admissions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)
- Write · [`table:access.automation_policies`](table-access-automation-policies.md), [`table:access.events`](table-access-events.md), [`table:access.grants`](table-access-grants.md), [`table:access.scopes`](table-access-scopes.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.events`](table-catalogue-events.md), [`table:catalogue.public_changes`](table-catalogue-public-changes.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:sources.registry`](table-sources-registry.md), [`table:sources.registry_events`](table-sources-registry-events.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md)
- Reads (inferred) · [`table:access.actors`](table-access-actors.md), [`table:access.automation_policies`](table-access-automation-policies.md), [`table:access.source_admissions`](table-access-source-admissions.md)
- Writes (inferred) · [`table:access.automation_policies`](table-access-automation-policies.md)
