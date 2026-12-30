# api.restore_close(uuid,uuid,text,timestamp with time zone)

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/operations.md) · [Index](inventory-api.md)

Close all normal entrypoints against a trusted secondary digest and retire outstanding sessions.

**routine** · planned · `013_operations`

`(p_backup uuid, p_nonce uuid, p_digest text, p_expires timestamp with time zone) → void`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_core_owner EXECUTE · egi_evidence_backup EXECUTE

## Connections

- Calls (inferred) · [`routine:access.check_input(boolean,text)`](routine-access-check-input-6d8a1595db.md), [`routine:access.check_version(boolean)`](routine-access-check-version-52c8aafd62.md), [`routine:sources.recovery_actor()`](routine-sources-recovery-actor-7af27bf62e.md)
- Reads (inferred) · [`table:sources.backup_sets`](table-sources-backup-sets.md), [`table:sources.restore_attempts`](table-sources-restore-attempts.md)
- Writes (inferred) · [`table:access.events`](table-access-events.md), [`table:access.invitations`](table-access-invitations.md), [`table:access.request_actors`](table-access-request-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:access.sessions`](table-access-sessions.md), [`table:ai.jobs`](table-ai-jobs.md), [`table:sources.restore_attempts`](table-sources-restore-attempts.md)
