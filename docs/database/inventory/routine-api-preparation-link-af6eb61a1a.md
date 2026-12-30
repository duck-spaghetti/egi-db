# api.preparation_link(uuid,uuid,bigint,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Link a verified original under separate workspace and source evidence grants.

**routine** · installed, consumer migration planned · `007_preparation`

`(p_preparation uuid, p_acquisition uuid, p_expected bigint, p_request uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_importer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

An acquisition may be linked to several authorized workspaces. Reuse the key on retry. A changed revision requires a fresh comparison.

### Example

```sql
SELECT * FROM api.preparation_link(:preparation,:acquisition,:revision,:request);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/07-preparation.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.requests`](table-preparation-requests.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md), [`table:sources.suppressions`](table-sources-suppressions.md)
- Write · [`table:ai.jobs`](table-ai-jobs.md), [`table:preparation.acquisition_links`](table-preparation-acquisition-links.md), [`table:preparation.history`](table-preparation-history.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.requests`](table-preparation-requests.md), [`table:sources.registry_events`](table-sources-registry-events.md), [`table:sources.uses`](table-sources-uses.md)

## Connections

- Calls (inferred) · [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md), [`routine:preparation.remember(uuid,uuid,uuid,text,jsonb,jsonb)`](routine-preparation-remember-174abfce36.md), [`routine:preparation.replayed(uuid,uuid,uuid,text,jsonb)`](routine-preparation-replayed-bbf173ab35.md), [`routine:sources.assert_evidence(uuid,uuid,boolean)`](routine-sources-assert-evidence-51b3cf9477.md)
- Reads (inferred) · [`table:preparation.preparations`](table-preparation-preparations.md), [`table:sources.acquisitions`](table-sources-acquisitions.md)
- Writes (inferred) · [`table:preparation.acquisition_links`](table-preparation-acquisition-links.md), [`table:sources.uses`](table-sources-uses.md)
