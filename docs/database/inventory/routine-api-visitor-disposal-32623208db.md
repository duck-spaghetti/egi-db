# api.visitor_disposal(integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

List this authorized writer’s pending removals from the quarantine namespace.

**routine** · installed, consumer migration planned · `016_visitor_contributions`

`(p_batch integer) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_writer EXECUTE

## Caller contract

Connect through `egi_evidence_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.

List this authorized writer’s pending removals from the quarantine namespace.

### Example

```sql
SELECT * FROM api.visitor_disposal(100);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/16-visitors.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:sources.storage_locations`](table-sources-storage-locations.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)

## Connections

- Calls (inferred) · [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md)
- Reads (inferred) · [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:sources.storage_locations`](table-sources-storage-locations.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
