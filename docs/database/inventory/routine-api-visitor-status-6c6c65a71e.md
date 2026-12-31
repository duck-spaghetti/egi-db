# api.visitor_status(text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/moderation.md) · [Index](inventory-api.md)

Return only the public status for one unexpired tracking capability.

**routine** · installed, consumer migration planned · `016_visitor_contributions`

`(p_code_digest text) → text`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_intake EXECUTE

## Caller contract

Connect through `egi_intake`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.

Return only the public status for one unexpired tracking capability.

### Example

```sql
SELECT * FROM api.visitor_status(:code_digest);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/16-visitors.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:catalogue.decisions`](table-catalogue-decisions.md), [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md)
- Mentions (inferred) · [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md)
- Reads (inferred) · [`table:catalogue.decisions`](table-catalogue-decisions.md), [`table:catalogue.entries`](table-catalogue-entries.md), [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md)
