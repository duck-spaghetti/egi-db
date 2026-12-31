# api.visitor_upload_begin(uuid,uuid,integer,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Reserve one private slot before storage I/O and commit the intent.

**routine** · installed, consumer migration planned · `016_visitor_contributions`

`(p_catalogue uuid, p_request uuid, p_slot integer, p_file jsonb) → uuid`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_writer EXECUTE

## Caller contract

Connect through `egi_evidence_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

Reserve one private slot before storage I/O and commit the intent.

### Example

```sql
SELECT * FROM api.visitor_upload_begin(:catalogue,:request,1,:file);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/16-visitors.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.intake_settings`](table-catalogue-intake-settings.md), [`table:catalogue.reports`](table-catalogue-reports.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
- Write · [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:catalogue.visitor_limits(uuid,text)`](routine-catalogue-visitor-limits-0e373b1c2b.md), [`routine:sources.visitor_writer(uuid)`](routine-sources-visitor-writer-a08b2d313d.md)
- Mentions (inferred) · [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
- Reads (inferred) · [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
- Writes (inferred) · [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
