# api.adapter_baseline()

[Home](../../README.md) · [Domain](../../domains/api.md) · [Contract](../../contracts/access.md) · [Index](inventory-api.md)

Check the login and exact installed Sqitch chain before adapter work.

**routine** · installed, consumer migration planned · `014_adapter_baseline` → `015_recovery_attestation` → `016_visitor_contributions` → `017_review_fixes` → `018_editorial_safeguards` → `019_editorial_lineage` → `020_retained_decisions` → `021_preparation_purge`

`() → TABLE(project text, terminal_change text, change_id text)`

plpgsql · definer · `search_path=pg_catalog, pg_temp`

Owner `egi_core_owner` · egi_ai_worker EXECUTE · egi_app_editor EXECUTE · egi_core_owner EXECUTE · egi_evidence_backup EXECUTE · egi_evidence_writer EXECUTE · egi_importer EXECUTE · egi_intake EXECUTE · egi_maintenance EXECUTE · egi_map_reader EXECUTE · egi_reference_writer EXECUTE · egi_session_broker EXECUTE · egi_transport_loader EXECUTE · egi_transport_reader EXECUTE

## Caller contract

Connect through `egi_ai_worker` or `egi_app_editor` or `egi_evidence_backup` or `egi_evidence_writer` or `egi_importer` or `egi_intake` or `egi_maintenance` or `egi_map_reader` or `egi_reference_writer` or `egi_session_broker` or `egi_transport_loader` or `egi_transport_reader`. Use the [role matrix](../../roles.md) for identity and scope requirements. An unauthorized call fails with `42501`.

Read in the current request. Start a fresh request after authority changes.

Compare the entire row to the authorized project, terminal change and Sqitch ID. Stop on any error or mismatch.

### Example

```sql
SELECT * FROM api.adapter_baseline();
```

Bind the named parameters to the types in the signature above. The provider exercises this operation in `tests/clients/baseline.py`. See the [example conventions](../README.md#examples) for request keys and version pins.

## Affected relations

Possible paths inferred through calls and triggers. Branches depend on the input. These links do not confer permission.

- Read · [`table:access.actors`](table-access-actors.md), [`table:access.restore_gate`](table-access-restore-gate.md), [`table:sources.restore_attempts`](table-sources-restore-attempts.md)

## Connections

- Calls (inferred) · [`routine:access.authorize(boolean)`](routine-access-authorize-5cb392160b.md), [`routine:access.login_group(name,oid)`](routine-access-login-group-400e97d789.md), [`routine:access.machine()`](routine-access-machine-b10234dd39.md), [`routine:access.member(name)`](routine-access-member-f0f663bfba.md), [`routine:sources.recovery_identity()`](routine-sources-recovery-identity-35d3139762.md)
- Reads (inferred) · [`table:access.restore_gate`](table-access-restore-gate.md), [`table:sources.restore_attempts`](table-sources-restore-attempts.md)
