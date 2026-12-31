# api.activity(timestamp with time zone,integer,integer)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/readers.md) · [Index](inventory-api.md)

Page operator event identifiers across domains without revealing credentials or original documents.

**routine** · installed, consumer migration planned · `012_readers`

`(p_since timestamp with time zone, p_limit integer DEFAULT 100, p_offset integer DEFAULT 0) → SETOF jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_app_editor EXECUTE · egi_core_owner EXECUTE

## Caller contract

Connect through `egi_app_editor`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.
Editor calls first [verify the session](../../contracts/access.md) in this transaction.

Administrator view of attributed actions. Restrict results to the operator. Refresh after a role change.

### Example

```sql
SELECT * FROM api.activity(:since,50,0);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/12-readers.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.events`](table-access-events.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:ai.events`](table-ai-events.md), [`table:catalogue.decisions`](table-catalogue-decisions.md), [`table:catalogue.events`](table-catalogue-events.md), [`table:geo.reviews`](table-geo-reviews.md), [`table:preparation.history`](table-preparation-history.md), [`table:sources.registry_events`](table-sources-registry-events.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)

## Connections

- Calls (inferred) · [`routine:access.actor(boolean,uuid,uuid,boolean)`](routine-access-actor-5eefcded15.md), [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md)
- Reads (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.events`](table-access-events.md), [`table:ai.events`](table-ai-events.md), [`table:catalogue.decisions`](table-catalogue-decisions.md), [`table:catalogue.events`](table-catalogue-events.md), [`table:geo.reviews`](table-geo-reviews.md), [`table:preparation.history`](table-preparation-history.md), [`table:sources.registry_events`](table-sources-registry-events.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)
