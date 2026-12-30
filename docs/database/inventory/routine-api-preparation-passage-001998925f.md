# api.preparation_passage(uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Retrieve one authorized assertion with exact record, source and recipe context.

**routine** · installed, consumer migration planned · `007_preparation`

`(p_preparation uuid, p_assertion uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_importer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Resolve an exact evidence passage with current authority. A forged assertion or lost permission cannot expose another workspace's text.

### Example

```sql
SELECT * FROM api.preparation_passage(:preparation,:assertion);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/07-preparation.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:preparation.acquisition_links`](table-preparation-acquisition-links.md), [`table:preparation.acquisition_records`](table-preparation-acquisition-records.md), [`table:preparation.assertions`](table-preparation-assertions.md), [`table:preparation.locators`](table-preparation-locators.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.processing_runs`](table-preparation-processing-runs.md), [`table:preparation.recipe_versions`](table-preparation-recipe-versions.md), [`table:preparation.record_versions`](table-preparation-record-versions.md), [`table:preparation.records`](table-preparation-records.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.suppressions`](table-sources-suppressions.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.require_acquisition(uuid,uuid,boolean)`](routine-preparation-require-acquisition-8f0b7afef8.md)
- Reads (inferred) · [`table:preparation.acquisition_records`](table-preparation-acquisition-records.md), [`table:preparation.assertions`](table-preparation-assertions.md), [`table:preparation.locators`](table-preparation-locators.md), [`table:preparation.processing_runs`](table-preparation-processing-runs.md), [`table:preparation.recipe_versions`](table-preparation-recipe-versions.md), [`table:preparation.record_versions`](table-preparation-record-versions.md), [`table:preparation.records`](table-preparation-records.md)
