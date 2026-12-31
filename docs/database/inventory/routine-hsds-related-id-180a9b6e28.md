# hsds.related_id(uuid,uuid)

[Home](../../README.md) · [Domain](../../domains/hsds.md) · [Contract](../../contracts/readers.md) · [Index](inventory-hsds.md)

Derive a stable identifier for a relation in the exchange projection.

**routine** · installed, consumer migration planned · `012_readers`

`(owner_id uuid, local_id uuid) → uuid`

sql · invoker · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE

## Connections

- Calls (inferred) · [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md)
- Target of calls (inferred) · [`routine:hsds.graph(jsonb)`](routine-hsds-graph-f640ecc1dd.md), [`routine:hsds.project(jsonb,text,uuid,uuid,uuid,uuid)`](routine-hsds-project-16f1207555.md)
