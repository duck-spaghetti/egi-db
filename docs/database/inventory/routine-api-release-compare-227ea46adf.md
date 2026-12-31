# api.release_compare(uuid,uuid,uuid,integer,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/publication.md) · [Index](inventory-api.md)

Compare listing versions and verification pins across two exact candidates.

**routine** · installed, consumer migration planned · `011_publication`

`(p_catalogue uuid, p_left uuid, p_right uuid, p_limit integer DEFAULT 100, p_offset integer DEFAULT 0) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_importer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Compare the selected listing versions. Null on the left represents an initial release. Inspect metadata and policy independently.

### Example

```sql
SELECT * FROM api.release_compare(:catalogue,:previous,:candidate,50,0);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/11-publication.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.release_entries`](table-catalogue-release-entries.md), [`table:catalogue.releases`](table-catalogue-releases.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md)
- Reads (inferred) · [`table:catalogue.release_entries`](table-catalogue-release-entries.md), [`table:catalogue.releases`](table-catalogue-releases.md)
