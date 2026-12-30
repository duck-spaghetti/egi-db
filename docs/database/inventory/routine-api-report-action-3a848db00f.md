# api.report_action(uuid,uuid,uuid,bigint,text,text,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Review an entry, attach an independent correction or defer and resume a decision.

**routine** · installed, consumer migration planned · `010_moderation` → `018_editorial_safeguards`

`(p_scope uuid, p_report uuid, p_entry uuid, p_expected bigint, p_action text, p_reason text, p_version uuid DEFAULT NULL::uuid) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

The receipt revision protects all its entries. A stale action raises 40001. Resuming a deferred entry never applies a correction by itself.

### Example

```sql
SELECT * FROM api.report_action(:scope,:report,:entry,:revision,'defer','Await response');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/10-moderation.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.identity_aliases`](table-catalogue-identity-aliases.md), [`table:catalogue.intake_settings`](table-catalogue-intake-settings.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:catalogue.reports`](table-catalogue-reports.md), [`table:catalogue.territories`](table-catalogue-territories.md), [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:geo.territory_revisions`](table-geo-territory-revisions.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md), [`view:catalogue.prepared_reports`](view-catalogue-prepared-reports.md)
- Write · [`table:access.events`](table-access-events.md), [`table:access.grants`](table-access-grants.md), [`table:access.scopes`](table-access-scopes.md), [`table:catalogue.assignments`](table-catalogue-assignments.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.corrections`](table-catalogue-corrections.md), [`table:catalogue.decisions`](table-catalogue-decisions.md), [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.events`](table-catalogue-events.md), [`table:catalogue.public_changes`](table-catalogue-public-changes.md), [`table:catalogue.reports`](table-catalogue-reports.md), [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:sources.registry`](table-sources-registry.md), [`table:sources.registry_events`](table-sources-registry-events.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:catalogue.log(uuid,uuid,text,text,jsonb,boolean)`](routine-catalogue-log-43570fb8ab.md), [`routine:catalogue.report_access(uuid,uuid,boolean)`](routine-catalogue-report-access-1abb09a723.md), [`routine:catalogue.report_log(catalogue.reports,uuid,uuid,text,text,jsonb)`](routine-catalogue-report-log-6e2a8e7c6e.md), [`routine:preparation.live(uuid)`](routine-preparation-live-817b6653a9.md)
- Mentions (inferred) · [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.reports`](table-catalogue-reports.md)
- Reads (inferred) · [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.identity_aliases`](table-catalogue-identity-aliases.md), [`table:catalogue.listings`](table-catalogue-listings.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.items`](table-preparation-items.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`view:catalogue.prepared_reports`](view-catalogue-prepared-reports.md)
- Target of calls (inferred) · [`routine:api.visitor_route(uuid,uuid,bigint,uuid,jsonb,text)`](routine-api-visitor-route-2331e249fb.md)
- Writes (inferred) · [`table:catalogue.corrections`](table-catalogue-corrections.md), [`table:catalogue.entries`](table-catalogue-entries.md)
