# api.preparation_rename(uuid,uuid,bigint,text,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/editorial.md) · [Index](inventory-api.md)

Rename a live private preparation once at the expected revision, preserving the original creation request.

**routine** · installed, consumer migration planned · `018_editorial_safeguards` → `019_editorial_lineage`

`(p_preparation uuid, p_request uuid, p_expected bigint, p_title text, p_reason text) → bigint`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Keep the same request and original revision on retry. Requires edit.

### Example

```sql
SELECT * FROM api.preparation_rename(:preparation,:request,:revision,'Roma Nord',:reason);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/18-editorial.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.requests`](table-preparation-requests.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)
- Write · [`table:ai.jobs`](table-ai-jobs.md), [`table:preparation.history`](table-preparation-history.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.requests`](table-preparation-requests.md), [`table:sources.registry_events`](table-sources-registry-events.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.visible_text(text)`](routine-access-visible-text-c2fcc3ece2.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md), [`routine:preparation.remember(uuid,uuid,uuid,text,jsonb,jsonb)`](routine-preparation-remember-174abfce36.md), [`routine:preparation.replayed(uuid,uuid,uuid,text,jsonb)`](routine-preparation-replayed-bbf173ab35.md)
- Mentions (inferred) · [`table:preparation.preparations`](table-preparation-preparations.md)
- Reads (inferred) · [`table:preparation.preparations`](table-preparation-preparations.md)
- Writes (inferred) · [`table:preparation.preparations`](table-preparation-preparations.md)
