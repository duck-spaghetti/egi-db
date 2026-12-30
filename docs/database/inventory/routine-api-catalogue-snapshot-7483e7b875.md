# api.catalogue_snapshot(uuid,text,uuid,uuid,uuid,text,timestamp with time zone,uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/readers.md) · [Index](inventory-api.md)

Bind one read mode, catalogue, version, actor, policy, language and instant to this transaction.

**routine** · installed, consumer migration planned · `012_readers`

`(p_catalogue uuid, p_mode text DEFAULT 'public'::text, p_release uuid DEFAULT NULL::uuid, p_preparation uuid DEFAULT NULL::uuid, p_territory uuid DEFAULT NULL::uuid, p_language text DEFAULT NULL::text, p_instant timestamp with time zone DEFAULT transaction_timestamp(), p_version uuid DEFAULT NULL::uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_map_reader EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_map_reader`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use one `REPEATABLE READ` transaction per response. Map may use read-only mode. An editor binds the session in a writable transaction. On `40001` start a new transaction.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Select a catalogue explicitly. The wrong isolation level raises 25001. Use the returned token unchanged and reopen it after any 40001.

### Example

```sql
SELECT * FROM api.catalogue_snapshot(:catalogue,'public',NULL,NULL,:territory,'it',:instant);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/12-evidence.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:catalogue.activations`](table-catalogue-activations.md), [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.releases`](table-catalogue-releases.md), [`table:catalogue.territories`](table-catalogue-territories.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:preparation.versions`](table-preparation-versions.md)

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md), [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:catalogue.input_access(uuid,uuid,boolean,uuid,boolean)`](routine-catalogue-input-access-77fa60682c.md), [`routine:preparation.check_pin(uuid,uuid)`](routine-preparation-check-pin-71dde4bebc.md)
- Mentions (inferred) · [`table:catalogue.catalogues`](table-catalogue-catalogues.md)
- Reads (inferred) · [`table:catalogue.activations`](table-catalogue-activations.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.releases`](table-catalogue-releases.md), [`table:catalogue.territories`](table-catalogue-territories.md), [`table:preparation.preparations`](table-preparation-preparations.md)
- Target of calls (inferred) · [`routine:catalogue.assert_snapshot(jsonb,boolean)`](routine-catalogue-assert-snapshot-4f24dccb70.md)
