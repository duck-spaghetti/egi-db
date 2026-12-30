# api.vocabulary_mapping(uuid,uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Resolve authorized source labels using a versioned mapping.

**routine** · installed, consumer migration planned · `005_references`

`(p_release uuid, p_axis uuid, p_source uuid) → TABLE(source_label text, mapping_version text, term_id uuid)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE · egi_reference_writer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_importer` or `egi_reference_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Read source-specific codes with their mapping version. Missing codes remain unmapped. Never substitute a later release.

### Example

```sql
SELECT * FROM api.vocabulary_mapping(:release,:axis,:source);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/05-references.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:taxonomy.source_mappings`](table-taxonomy-source-mappings.md)

## Connections

- Calls (inferred) · [`routine:access.need(text,uuid,text,boolean,uuid,boolean)`](routine-access-need-f387ddf0c3.md)
- Reads (inferred) · [`table:taxonomy.source_mappings`](table-taxonomy-source-mappings.md)
