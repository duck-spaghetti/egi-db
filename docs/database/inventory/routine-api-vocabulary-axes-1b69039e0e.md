# api.vocabulary_axes(uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

List exact release and axis identifiers.

**routine** · installed, consumer migration planned · `005_references`

`(p_release uuid DEFAULT NULL::uuid) → TABLE(release_id uuid, vocabulary text, version text, axis_id uuid, axis_code text, label text)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE · egi_reference_writer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_importer` or `egi_reference_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Use the selected release for a reproducible list. Keep the returned axis IDs with it when requesting terms.

### Example

```sql
SELECT * FROM api.vocabulary_axes(:release);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/05-references.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:taxonomy.axes`](table-taxonomy-axes.md), [`table:taxonomy.release_axes`](table-taxonomy-release-axes.md), [`table:taxonomy.releases`](table-taxonomy-releases.md), [`table:taxonomy.vocabularies`](table-taxonomy-vocabularies.md)

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md)
- Reads (inferred) · [`table:taxonomy.axes`](table-taxonomy-axes.md), [`table:taxonomy.release_axes`](table-taxonomy-release-axes.md), [`table:taxonomy.releases`](table-taxonomy-releases.md), [`table:taxonomy.vocabularies`](table-taxonomy-vocabularies.md)
