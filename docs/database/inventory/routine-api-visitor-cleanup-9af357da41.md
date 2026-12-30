# api.visitor_cleanup(integer,boolean)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Preview or apply a bounded pass over expiring codes, contacts and attachments.

**routine** · installed, consumer migration planned · `016_visitor_contributions`

`(p_batch integer, p_apply boolean) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_maintenance EXECUTE

## Caller contract

Connect through `egi_maintenance`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

Preview or apply a bounded pass over expiring codes, contacts and attachments.

### Example

```sql
SELECT * FROM api.visitor_cleanup(100,false);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/16-visitors.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:catalogue.submissions`](table-catalogue-submissions.md), [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
- Write · [`table:catalogue.submissions`](table-catalogue-submissions.md), [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md)
- Reads (inferred) · [`table:catalogue.submissions`](table-catalogue-submissions.md), [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
- Writes (inferred) · [`table:catalogue.submissions`](table-catalogue-submissions.md), [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
