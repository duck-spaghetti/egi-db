# api.restore_open(uuid,jsonb,text,jsonb,jsonb)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/operations.md) · [Index](inventory-api.md)

Validate the leased registry, manifest and copies, then reduce recovered authority and invalidate releases.

**routine** · installed, consumer migration planned · `013_operations` → `018_editorial_safeguards`

`(p_nonce uuid, p_manifest jsonb, p_receipt text, p_registry jsonb, p_copies jsonb) → jsonb`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_backup EXECUTE

## Caller contract

Connect through `egi_evidence_backup`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

Use a different transaction from closure. Incomplete copies raise 22023, a mismatched copy raises 22000 and stale authority raises 40001. Failure leaves the gate closed.

### Example

```sql
SELECT * FROM api.restore_open(:nonce,:manifest,:receipt,:registry,:verified_copies);
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/clients/recovery.py`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.contents`](table-sources-contents.md), [`table:sources.registry_events`](table-sources-registry-events.md), [`table:sources.registry_fences`](table-sources-registry-fences.md), [`table:sources.restore_attempts`](table-sources-restore-attempts.md), [`table:sources.storage_locations`](table-sources-storage-locations.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)
- Write · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.events`](table-access-events.md), [`table:access.grants`](table-access-grants.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.scopes`](table-access-scopes.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:catalogue.active_targets`](table-catalogue-active-targets.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.intake_settings`](table-catalogue-intake-settings.md), [`table:catalogue.public_changes`](table-catalogue-public-changes.md), [`table:catalogue.public_state`](table-catalogue-public-state.md), [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:sources.backup_contents`](table-sources-backup-contents.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry`](table-sources-registry.md), [`table:sources.registry_events`](table-sources-registry-events.md), [`table:sources.registry_fences`](table-sources-registry-fences.md), [`table:sources.restore_attempts`](table-sources-restore-attempts.md), [`table:sources.storage_locations`](table-sources-storage-locations.md), [`table:sources.suppressions`](table-sources-suppressions.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:access.digest(jsonb)`](routine-access-digest-a7a7251e6c.md), [`routine:access.has_text(text)`](routine-access-has-text-c8f8055835.md), [`routine:access.shape(jsonb,text[],text[])`](routine-access-shape-e7bc6630da.md), [`routine:sources.add_location(uuid,jsonb,boolean)`](routine-sources-add-location-9171c3c262.md), [`routine:sources.content_manifest()`](routine-sources-content-manifest-d773d01aa4.md), [`routine:sources.recovery_actor()`](routine-sources-recovery-actor-7af27bf62e.md), [`routine:sources.try_registry(boolean)`](routine-sources-try-registry-10286ff403.md)
- Mentions (inferred) · [`table:catalogue.public_state`](table-catalogue-public-state.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.restore_attempts`](table-sources-restore-attempts.md)
- Reads (inferred) · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:sources.acquisitions`](table-sources-acquisitions.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.contents`](table-sources-contents.md), [`table:sources.registry_events`](table-sources-registry-events.md), [`table:sources.restore_attempts`](table-sources-restore-attempts.md)
- Writes (inferred) · [`table:access.accounts`](table-access-accounts.md), [`table:access.actors`](table-access-actors.md), [`table:access.events`](table-access-events.md), [`table:access.grants`](table-access-grants.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:catalogue.active_targets`](table-catalogue-active-targets.md), [`table:catalogue.catalogues`](table-catalogue-catalogues.md), [`table:catalogue.public_state`](table-catalogue-public-state.md), [`table:preparation.preparations`](table-preparation-preparations.md), [`table:sources.backup_contents`](table-sources-backup-contents.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.registry_events`](table-sources-registry-events.md), [`table:sources.registry_fences`](table-sources-registry-fences.md), [`table:sources.restore_attempts`](table-sources-restore-attempts.md), [`table:sources.suppressions`](table-sources-suppressions.md)
