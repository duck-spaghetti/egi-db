# api.sync_history(uuid,uuid,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Inspect confirmed batches, retained discrepancies and selective retries.

**routine** · installed, consumer migration planned · `007_preparation`

`(p_preparation uuid, p_version uuid DEFAULT NULL::uuid, p_limit integer DEFAULT 50) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_importer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Inspect confirmed versions, conflicts and missing keys before a selective retry. Keep manual changes until reviewed.

### Example

```sql
SELECT * FROM api.sync_history(:preparation,:sync_version,50);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/07-preparation.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.sync_entries`](table-preparation-sync-entries.md), [`table:preparation.sync_versions`](table-preparation-sync-versions.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.sync_result(uuid)`](routine-preparation-sync-result-5f8948742d.md)
- Reads (inferred) · [`table:preparation.sync_versions`](table-preparation-sync-versions.md)
