# api.preparation_history(uuid,uuid,integer,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/preparation.md) · [Index](inventory-api.md)

Read attributed actions or the exact versions of one item.

**routine** · installed, consumer migration planned · `007_preparation`

`(p_preparation uuid, p_item uuid DEFAULT NULL::uuid, p_limit integer DEFAULT 100, p_offset integer DEFAULT 0) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_importer EXECUTE

## Caller contract

Connect through `egi_app_editor` or `egi_importer`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Page attributed events. The optional item is scoped to the preparation. Access to an event does not grant access to evidence bytes.

### Example

```sql
SELECT * FROM api.preparation_history(:preparation,:item,50,0);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/07-preparation.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:cards.entity_revisions`](table-cards-entity-revisions.md), [`table:cards.value_decisions`](table-cards-value-decisions.md), [`table:preparation.history`](table-preparation-history.md), [`table:preparation.item_versions`](table-preparation-item-versions.md), [`table:preparation.preparations`](table-preparation-preparations.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:preparation.authorize(uuid,text,boolean,uuid,boolean)`](routine-preparation-authorize-91ca275bb4.md), [`routine:preparation.body(uuid)`](routine-preparation-body-06dcf5dcb1.md)
- Reads (inferred) · [`table:cards.value_decisions`](table-cards-value-decisions.md), [`table:preparation.history`](table-preparation-history.md), [`table:preparation.item_versions`](table-preparation-item-versions.md)
