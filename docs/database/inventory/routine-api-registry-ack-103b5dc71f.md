# api.registry_ack(uuid,text)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Confirm publication of the exact registry digest to the secondary.

**routine** · installed, consumer migration planned · `004_sources` → `018_editorial_safeguards`

`(p_nonce uuid, p_digest text) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_backup EXECUTE

## Caller contract

Connect through `egi_evidence_backup`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

After committing and publishing the exported secondary head, acknowledge that exact digest. Re-export on disagreement and never acknowledge a guessed head.

### Example

```sql
SELECT * FROM api.registry_ack(:nonce,:digest);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/04-sources.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.grants`](table-access-grants.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:sources.registry_events`](table-sources-registry-events.md), [`table:sources.registry_fences`](table-sources-registry-fences.md), [`table:sources.suppressions`](table-sources-suppressions.md)
- Write · [`table:sources.registry_fences`](table-sources-registry-fences.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.require_write()`](routine-access-require-write-e264367f67.md), [`routine:sources.registry_snapshot()`](routine-sources-registry-snapshot-c66898badb.md), [`routine:sources.try_registry(boolean)`](routine-sources-try-registry-10286ff403.md)
- Reads (inferred) · [`table:sources.registry_fences`](table-sources-registry-fences.md)
- Writes (inferred) · [`table:sources.registry_fences`](table-sources-registry-fences.md)
