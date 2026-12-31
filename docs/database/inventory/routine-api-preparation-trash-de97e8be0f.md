# api.preparation_trash(uuid,bigint,boolean,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Trash or restore a managed ordinary workspace against an expected revision.

**routine** · installed, consumer migration planned · `007_preparation` → `021_preparation_purge`

`(p_preparation uuid, p_expected bigint, p_remove boolean, p_reason text) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. If the [registry protocol](../../contracts/sources.md) applies, mark the secondary pending, begin the fence in this transaction and reconcile after commit.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Use false to restore eligible work. The intake preparation is protected. A live backup may require a registry marker before trashing.

### Example

```sql
SELECT * FROM api.preparation_trash(:preparation,:revision,true,'Retire workspace');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/07-preparation.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)
- Write · [`table:ai.jobs`](table-ai-jobs.md), [`table:preparation.history`](table-preparation-history.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:sources.registry_events`](table-sources-registry-events.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md)
- Mentions (inferred) · [`table:preparation.preparations`](table-preparation-preparations.md)
- Reads (inferred) · [`table:preparation.preparations`](table-preparation-preparations.md)
- Writes (inferred) · [`table:preparation.preparations`](table-preparation-preparations.md)
