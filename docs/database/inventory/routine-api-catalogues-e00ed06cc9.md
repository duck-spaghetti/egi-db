# api.catalogues(boolean)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/readers.md) · [Index](inventory-api.md)

List visible catalogue choices and their exact territory options without inferring a default.

**routine** · installed, consumer migration planned · `012_readers`

`(p_public boolean DEFAULT true) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_map_reader EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_map_reader`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

List publicly available selections. Staff may explicitly request the authorized private listing. Never choose by territory alone.

### Example

```sql
SELECT * FROM api.catalogues(true);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/12-readers.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.intake_settings`](table-catalogue-intake-settings.md), [`table:catalogue.releases`](table-catalogue-releases.md), [`table:catalogue.territories`](table-catalogue-territories.md), [`table:geo.territories`](table-geo-territories.md), [`table:geo.territory_revisions`](table-geo-territory-revisions.md)

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md), [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md)
- Reads (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.intake_settings`](table-catalogue-intake-settings.md), [`table:catalogue.releases`](table-catalogue-releases.md), [`table:catalogue.territories`](table-catalogue-territories.md), [`table:geo.territories`](table-geo-territories.md), [`table:geo.territory_revisions`](table-geo-territory-revisions.md)
