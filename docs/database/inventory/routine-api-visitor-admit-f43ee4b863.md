# api.visitor_admit(uuid,uuid,uuid,bigint,jsonb,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Promote a single reviewed attachment into a retained source acquisition.

**routine** · installed, consumer migration planned · `016_visitor_contributions` → `017_review_fixes` → `018_editorial_safeguards`

`(p_catalogue uuid, p_report uuid, p_upload uuid, p_expected bigint, p_policy jsonb, p_reason text) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Promote a single reviewed attachment into a retained source acquisition.

### Example

```sql
SELECT * FROM api.visitor_admit(:catalogue,:report,:upload,:revision,:policy,:reason);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/16-visitors.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.intake_settings`](table-catalogue-intake-settings.md), [`table:catalogue.reports`](table-catalogue-reports.md), [`table:catalogue.territories`](table-catalogue-territories.md), [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:geo.territory_revisions`](table-geo-territory-revisions.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.contents`](table-sources-contents.md), [`table:sources.storage_locations`](table-sources-storage-locations.md), [`table:sources.suppressions`](table-sources-suppressions.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
- Write · [`table:catalogue.assignments`](table-catalogue-assignments.md), [`table:catalogue.decisions`](table-catalogue-decisions.md), [`table:catalogue.reports`](table-catalogue-reports.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.contents`](table-sources-contents.md), [`table:sources.intents`](table-sources-intents.md), [`table:sources.resources`](table-sources-resources.md), [`table:sources.storage_locations`](table-sources-storage-locations.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.report_access(uuid,uuid,boolean)`](routine-catalogue-report-access-1abb09a723.md), [`routine:catalogue.report_log(catalogue.reports,uuid,uuid,text,text,jsonb)`](routine-catalogue-report-log-6e2a8e7c6e.md), [`routine:sources.add_location(uuid,jsonb,boolean)`](routine-sources-add-location-9171c3c262.md), [`routine:sources.available(uuid)`](routine-sources-available-93ca378010.md)
- Mentions (inferred) · [`table:catalogue.reports`](table-catalogue-reports.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
- Reads (inferred) · [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.contents`](table-sources-contents.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
- Writes (inferred) · [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.contents`](table-sources-contents.md), [`table:sources.intents`](table-sources-intents.md), [`table:sources.resources`](table-sources-resources.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
