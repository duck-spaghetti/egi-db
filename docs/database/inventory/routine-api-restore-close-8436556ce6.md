# api.restore_close(uuid,uuid,text,timestamp with time zone)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/operations.md) · [Index](inventory-api.md)

Close all normal entrypoints against a trusted secondary digest and retire outstanding sessions.

**routine** · installed, consumer migration planned · `013_operations` → `015_recovery_attestation` → `018_editorial_safeguards`

`(p_backup uuid, p_nonce uuid, p_digest text, p_expires timestamp with time zone) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_backup EXECUTE

## Caller contract

Connect through `egi_evidence_backup`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Use `READ COMMITTED`. Commit before advancing the caller’s state.

Commit closure separately. An invalid lease raises 22023. A consumed nonce cannot reopen a restored database. Use an independently verified head.

### Example

```sql
SELECT * FROM api.restore_close(:backup,:nonce,:head_digest,clock_timestamp()+interval '20 minutes');
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/clients/recovery.py`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.restore_attempts`](table-sources-restore-attempts.md)
- Write · [`table:access.events`](table-access-events.md), [`table:access.invitations`](table-access-invitations.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:catalogue.intake_settings`](table-catalogue-intake-settings.md), [`table:catalogue.visitor_receipts`](table-catalogue-visitor-receipts.md), [`table:catalogue.visitor_settings`](table-catalogue-visitor-settings.md), [`table:sources.restore_attempts`](table-sources-restore-attempts.md), [`table:sources.visitor_uploads`](table-sources-visitor-uploads.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:sources.recovery_actor()`](routine-sources-recovery-actor-7af27bf62e.md), [`routine:sources.try_registry(boolean)`](routine-sources-try-registry-10286ff403.md)
- Reads (inferred) · [`table:access.restore_gate`](table-access-restore-gate.md), [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.restore_attempts`](table-sources-restore-attempts.md)
- Writes (inferred) · [`table:access.events`](table-access-events.md), [`table:access.invitations`](table-access-invitations.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:sources.restore_attempts`](table-sources-restore-attempts.md)
