# api.address_suggest(text,text,uuid,boolean,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/references.md) · [Index](inventory-api.md)

Return bounded normalized street or civic suggestions for the active build.

**routine** · installed, consumer migration planned · `005_references`

`(query text, street text DEFAULT NULL::text, snapshot uuid DEFAULT NULL::uuid, allow_approximate_coordinates boolean DEFAULT false, input_revision text DEFAULT NULL::text) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE · egi_map_reader EXECUTE · egi_reference_writer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_importer` or `egi_map_reader` or `egi_reference_writer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

An unavailable build raises 55000. Short input has its own outcome. Use the returned snapshot for the civic lookup.

### Example

```sql
SELECT * FROM api.address_suggest('ostiense');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/05-address-search.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:geo.active_address_builds`](table-geo-active-address-builds.md), [`table:geo.address_builds`](table-geo-address-builds.md), [`table:geo.civic_numbers`](table-geo-civic-numbers.md), [`table:geo.streets`](table-geo-streets.md)

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:geo.suggest(text,text,uuid,boolean,text)`](routine-geo-suggest-61579bb3ac.md)
