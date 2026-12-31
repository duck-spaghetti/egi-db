# api.preparation_run(uuid,uuid,text,text,jsonb,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Pin a recipe and parameters for an attributed run.

**routine** · installed, consumer migration planned · `007_preparation`

`(p_preparation uuid, p_request uuid, p_code text, p_version text, p_rules jsonb, p_parameters jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_importer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Pin rules, version and parameters. Reusing the same recipe version with other rules raises 40001.

### Example

```sql
SELECT * FROM api.preparation_run(:preparation,:request,'meals','v2','{"map":"names","transform":"trim"}','{"mapping_version":"2"}');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/07-preparation.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.recipe_versions`](table-preparation-recipe-versions.md), [`table:preparation.recipes`](table-preparation-recipes.md), [`table:preparation.requests`](table-preparation-requests.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)
- Write · [`table:ai.jobs`](table-ai-jobs.md), [`table:preparation.history`](table-preparation-history.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.processing_runs`](table-preparation-processing-runs.md), [`table:preparation.recipe_versions`](table-preparation-recipe-versions.md), [`table:preparation.recipes`](table-preparation-recipes.md), [`table:preparation.requests`](table-preparation-requests.md), [`table:sources.registry_events`](table-sources-registry-events.md)

## Connections

- Calls (inferred) · [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.note(uuid,uuid,text,text,jsonb)`](routine-preparation-note-eede0d6308.md), [`routine:preparation.remember(uuid,uuid,uuid,text,jsonb,jsonb)`](routine-preparation-remember-174abfce36.md), [`routine:preparation.replayed(uuid,uuid,uuid,text,jsonb)`](routine-preparation-replayed-bbf173ab35.md)
- Reads (inferred) · [`table:preparation.recipe_versions`](table-preparation-recipe-versions.md), [`table:preparation.recipes`](table-preparation-recipes.md)
- Writes (inferred) · [`table:preparation.processing_runs`](table-preparation-processing-runs.md), [`table:preparation.recipe_versions`](table-preparation-recipe-versions.md), [`table:preparation.recipes`](table-preparation-recipes.md)
