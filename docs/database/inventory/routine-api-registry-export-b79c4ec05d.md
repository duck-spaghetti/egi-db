# api.registry_export()

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Export the effective rights ceiling and suppressions for encrypted storage.

**routine** · installed, consumer migration planned · `004_sources` → `018_editorial_safeguards`

`() → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_backup EXECUTE

## Caller contract

Connect through `egi_evidence_backup`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.

Read the committed high-water mark, registry, nonce and digest. Repeat after any intervening loss until the acknowledged export matches.

### Example

```sql
SELECT * FROM api.registry_export();
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/04-sources.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:sources.registry_events`](table-sources-registry-events.md), [`table:sources.registry_fences`](table-sources-registry-fences.md), [`table:sources.suppressions`](table-sources-suppressions.md)

## Connections

- Calls (inferred) · [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:sources.registry_snapshot()`](routine-sources-registry-snapshot-c66898badb.md), [`routine:sources.try_registry(boolean)`](routine-sources-try-registry-10286ff403.md)
- Reads (inferred) · [`table:sources.registry_events`](table-sources-registry-events.md), [`table:sources.registry_fences`](table-sources-registry-fences.md)
