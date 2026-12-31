# api.backup_manifest(uuid)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/sources.md) · [Index](inventory-api.md)

Pin all content in the repeatable-read dump snapshot.

**routine** · installed, consumer migration planned · `004_sources`

`(p_backup uuid) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_backup EXECUTE

## Caller contract

Connect through `egi_evidence_backup`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `REPEATABLE READ` after committing the backup handle. Keep the transaction open until the dump using the same snapshot finishes.

Export this transaction's snapshot while it is still open. The wrong isolation level raises 22023. Reuse the exact manifest at completion.

### Example

```sql
SELECT * FROM api.backup_manifest(:backup);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/contract/04-sources.sql`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.contents`](table-sources-contents.md), [`table:sources.registry_events`](table-sources-registry-events.md), [`table:sources.storage_locations`](table-sources-storage-locations.md)
- Write · [`table:sources.backup_contents`](table-sources-backup-contents.md), [`table:sources.backup_sets`](table-sources-backup-sets.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:sources.content_manifest()`](routine-sources-content-manifest-d773d01aa4.md), [`routine:sources.registry_policy()`](routine-sources-registry-policy-6a0d384119.md)
- Mentions (inferred) · [`table:sources.backup_sets`](table-sources-backup-sets.md)
- Reads (inferred) · [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.contents`](table-sources-contents.md), [`table:sources.registry_events`](table-sources-registry-events.md)
- Writes (inferred) · [`table:sources.backup_contents`](table-sources-backup-contents.md), [`table:sources.backup_sets`](table-sources-backup-sets.md)
