# api.catalogue_history(uuid,bigint,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/catalogue.md) · [Index](inventory-api.md)

Page attributed working events by descending event key.

**routine** · installed, consumer migration planned · `009_catalogue`

`(p_catalogue uuid, p_before bigint DEFAULT NULL::bigint, p_limit integer DEFAULT 100) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Page local attributed events. Use the previous event boundary for older changes. A different catalogue needs its own permission.

### Example

```sql
SELECT * FROM api.catalogue_history(:catalogue,NULL,50);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/09-catalogue.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.events`](table-catalogue-events.md), [`table:preparation.preparations`](table-preparation-preparations.md)

## Connections

- Calls (inferred) · [`routine:access.allowed(uuid,text,uuid,text)`](routine-access-allowed-84b5caf35c.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:catalogue.authorize(uuid,text,boolean,uuid,boolean)`](routine-catalogue-authorize-969da21c08.md), [`routine:preparation.live(uuid)`](routine-preparation-live-817b6653a9.md)
- Reads (inferred) · [`table:catalogue.adoptions`](table-catalogue-adoptions.md), [`table:catalogue.events`](table-catalogue-events.md)
