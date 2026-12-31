# api.catalogue_check(jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/readers.md) · [Index](inventory-api.md)

Revalidate the cache identity in a fresh consistent transaction without authorizing the old token.

**routine** · installed, consumer migration planned · `012_readers`

`(p_snapshot jsonb) → boolean`

sql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_map_reader EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_map_reader`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use one `REPEATABLE READ` transaction per response. Map may use read-only mode. An editor binds the session in a writable transaction. On `40001` start a new transaction.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Recompute authorization and token material. On 40001 restart the request from a fresh snapshot. A successful check alone cannot extend session life.

### Example

```sql
SELECT * FROM api.catalogue_check(:snapshot);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/12-readers.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:catalogue.activations`](table-catalogue-activations.md), [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.releases`](table-catalogue-releases.md), [`table:catalogue.territories`](table-catalogue-territories.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.versions`](table-preparation-versions.md)

## Connections

- Calls (inferred) · [`routine:catalogue.assert_snapshot(jsonb,boolean)`](routine-catalogue-assert-snapshot-4f24dccb70.md)
