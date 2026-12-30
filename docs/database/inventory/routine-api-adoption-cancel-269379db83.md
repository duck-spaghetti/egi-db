# api.adoption_cancel(uuid,uuid,uuid,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-api.md)

Retire a pending comparison, preserving all decisions and earlier assignments.

**routine** · installed, consumer migration planned · `009_catalogue`

`(p_catalogue uuid, p_adoption uuid, p_token uuid, p_reason text) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Cancel a staged selection with its current token. A subsequent selection needs a new request. An installed version remains intact.

### Example

```sql
SELECT * FROM api.adoption_cancel(:catalogue,:adoption,:token,'Incorrect input');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/09-catalogue.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.intake_settings`](table-catalogue-intake-settings.md), [`table:catalogue.match_candidates`](table-catalogue-match-candidates.md), [`table:catalogue.reports`](table-catalogue-reports.md), [`table:catalogue.territories`](table-catalogue-territories.md), [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:geo.territory_revisions`](table-geo-territory-revisions.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
- Write · [`table:access.events`](table-access-events.md), [`table:access.grants`](table-access-grants.md), [`table:access.scopes`](table-access-scopes.md), [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.assignments`](table-catalogue-assignments.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.decisions`](table-catalogue-decisions.md), [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.events`](table-catalogue-events.md), [`table:catalogue.public_changes`](table-catalogue-public-changes.md), [`table:catalogue.reports`](table-catalogue-reports.md), [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:sources.registry`](table-sources-registry.md), [`table:sources.registry_events`](table-sources-registry-events.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)

## Connections

- Calls (inferred) · [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md), [`routine:catalogue.pending(uuid,uuid,uuid,uuid,boolean)`](routine-catalogue-pending-2d9ce4e06e.md)
- Writes (inferred) · [`table:catalogue.adoptions`](table-catalogue-adoptions.md)
