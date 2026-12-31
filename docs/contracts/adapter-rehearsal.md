# Provider rehearsal for importer and app

[Preflight](access.md#adapter-preflight) · [Storage](sources.md) · [Preparation](preparation.md) · [Recovery](operations.md)

Use the [isolated toolchain](../development.md) from this provider checkout.
Run these commands sequentially without consumer service settings.

```sh
python3 scripts/check.py --profile quick --json
python3 scripts/check.py --profile integration --json
```

The integration profile includes native and Sqitch runs. For a standalone
registry run use `python3 scripts/sqitch_disposable.py`. Never run the
fixtures directly against a retained instance. The provider owns fixture
logins only on its temporary clusters. `tests/clients/baseline.py` opens real
read-only sessions, checks an unregistered member, mixed membership,
private access and a damaged chain. The runner stops at 013 before 014.
The module lifecycle test loads a timetable and registers a loader at 013,
expects 42883, checks each prefix from 014 through the current change, checks the same login and retained timetable,
then installs a real later change and expects rejection. Before upgrading,
it creates a catalogue at 014 and removes the creator's catalogue rights.
The upgrade must provision the reserved source without restoring those
catalogue rights. Verify the same prefix on the restored copy. On an empty
installation, the test also injects missing, disabled and misconfigured
triggers. Run the [visitor fixture](visitors.md) for scoped admissions,
private submissions and publication decisions. The concurrent tests cover
a policy reduction while the submitter is waiting and both lock orders
between catalogue review and the independent registry.

## Responsibilities and grants

An operator provisions dedicated logins and gives the verified administrator
the actor UUIDs. In the app, begin a writable transaction, verify the admin
session with purpose `write` and call `api.set_grants` per actor and resource.
Each array replaces the entire set. Preserve other approved rights explicitly.
Use an empty array to revoke all. A scoped manager can delegate within that
scope. Importer never grants rights or opens an editor session.

| Group | Resource and scope for this rehearsal |
| --- | --- |
| egi_evidence_writer | Source edit and evidence for acquisition and the specific visitor origin. The registering fixture owns the source. Manage is needed for suppression. |
| egi_importer | Source read and evidence. Preparation read, edit, run and evidence for the tested workflow. The broader fixture also exercises adopt separately. |
| egi_app_editor | Verified admin or scoped manager for grants. Separate admin admission. Readers of linked originals need evidence on both resources. |
| egi_reference_writer, egi_transport_loader | Dedicated machine bindings for their own builds or feeds. No evidence administration. |
| egi_evidence_backup | Operator for snapshot, receipt, registry publication and restore. No importer delegation. |
| egi_maintenance | Operator for audit, queue, dry-run retention and bounded sweep. |

```sql
BEGIN;
SELECT api.verify_session(:admin_digest,'write');
SELECT api.set_grants('source',:source,:importer_actor,'{read,evidence}');
SELECT api.set_grants('preparation',:prep,:importer_actor,'{read,edit,run,evidence}');
COMMIT;
```

For protected losses the backup coordinator first durably marks the independent
secondary head pending with a fresh nonce. Only then may the verified app
transaction call `api.registry_begin(:nonce)` before reducing rights. Commit,
export as backup, persist and reread the registry and digest independently,
then call `api.registry_ack(:nonce,:digest)`. Reconcile even after abort or
uncertain commit. Never acknowledge an unverified write. Unfenced loss or
a second outstanding loss raises 55000. See [restrictions](sources.md#restrictions-after-backup).

## Synthetic cases

1. In `tests/contract/04-sources.sql` commit `api.evidence_begin` before I/O.
   Premature finish fails with 22023. A hypothetical verified two-byte
   receipt replays exactly. A second observation with unknown acquisition date stays protected. A conflicting
   digest fails with 22000 on initial finish. Changed replay fails with
   40001. Record a running extraction then `api.evidence_step(:op,'failed','parsing')`.
   Inspect status and the original, retry under a new key and resolve
   the pinned alias. See [receipt parameters](sources.md#commit-before-io).
2. In `tests/contract/07-preparation.sql` the writer commits two intents
   separately and finishes both originals against one delivery. Use UTF8
   bytes for CSV `1,"A,B"` and JSON `[{"name":"Caffè"}]`. Link both acquisitions,
   ingest their byte ranges and seal one manifest with scope city and two
   members. Each pins key, run_id, acquisition_id, count 1 and sha256.
   Repeat the seal for the same receipt. Changed scope fails with 40001.

```sql
SELECT api.edition_seal(:prep,:source,:delivery,:manifest);
SELECT * FROM api.edition_receipts(:prep,:delivery);
SELECT api.edition_value(:prep,:edition,'locations','r2','[1]')->>'value';
SELECT api.edition_value(:prep,:edition,'schools','r1','["name"]')->>'value';
```

Expect `A,B` and `Caffè`. The two rollback probes independently remove
source evidence and suppress the JSON acquisition. Both deny the affected
selector with 42501. Committed losses are exercised in recovery.

3. In `tests/clients/recovery.py` commit backup_begin, freeze backup_manifest
   and pg_export_snapshot together in REPEATABLE READ, dump while open,
   finish with synthetic receipt `secondary-copy-1`. Revoke and suppress
   after the dump. Restore privately, commit restore_close with a fresh
   nonce and a 20-minute lease. Reject a stale head (40001), missing copy
   (22023) and mismatched digest (22000). Reopen separately with all copies.
   Confirm restrictions survived and acknowledge the new independent head.
4. In `tests/contract/13-operations.sql` expect no initial role_audit rows.
   Query operations_queue and retention_plan separately. Run maintenance_sweep
   in dry mode before bounded apply. Never delete originals from this workflow.

The registry and storage receipts in these tests are synthetic. Provider
success does not certify external object-store writes, durable independent
locking, recovery across clusters, consumer credentials or end-to-end adapters.
