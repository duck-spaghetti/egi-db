# api.ai_fail(uuid,uuid,uuid,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/ai.md) · [Index](inventory-api.md)

Record a bounded failure code and retain uncertain post-dispatch costs.

**routine** · installed, consumer migration planned · `008_ai`

`(p_job uuid, p_lease uuid, p_dispatch uuid, p_code text) → text`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_ai_worker EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_ai_worker`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

Use null before dispatch and the exact dispatch ID afterwards. A timeout after sending requires cost reconciliation. Never retry a paid call blindly.

### Example

```sql
SELECT * FROM api.ai_fail(:job,:lease,NULL,'provider');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/08-ai.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:preparation.preparations`](table-preparation-preparations.md)
- Write · [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:ai.leased(uuid,uuid,uuid)`](routine-ai-leased-5630f764a2.md)
- Mentions (inferred) · [`table:ai.jobs`](table-ai-jobs.md)
- Writes (inferred) · [`table:ai.events`](table-ai-events.md), [`table:ai.jobs`](table-ai-jobs.md)
