# api.public_sequence(uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/publication.md) · [Index](inventory-api.md)

Read the current global cache generation or exact catalogue public state.

**routine** · installed, consumer migration planned · `011_publication`

`(p_catalogue uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_map_reader EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_map_reader`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Use the catalogue and global generation in cache keys. Omitting the argument reads the global state. Recheck when serving a cached projection.

### Example

```sql
SELECT * FROM api.public_sequence(:catalogue);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/11-publication.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.public_state`](table-catalogue-public-state.md)

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md)
- Mentions (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md)
- Reads (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.public_state`](table-catalogue-public-state.md)
