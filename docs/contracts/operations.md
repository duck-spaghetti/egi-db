# Recover a snapshot and run maintenance

[Home](../README.md) · [Backup protocol](sources.md) · [Operator guide](../operations/structural-recovery.md) · [Permissions](access.md)

Reopening invalidates [visitor codes and temporary evidence](visitors.md). Reconcile quarantine storage separately. Audit grants on newly provisioned sources before resuming uploads.

## Who may reopen a database?

The designated `egi_evidence_backup` login must still be a direct,
unprivileged member and match the registered name, OID and group. Restore
into an isolated, disconnected database. Keep network access closed
throughout the procedure. A rebuild on a different cluster needs an
explicitly reviewed operator reconciliation of identities offline before
first access. An unrecognized login fails closed. Never equate two actors
by a reused role name.

Use the current **independent** secondary head. The secondary store must
prevent concurrent updates while it issues a one-use lease. Require its
receipt, backup identity, registry and digest. Refuse an unavailable,
stale or pending head. SQL checks the digest and high-water mark supplied
by this trusted operator. It cannot observe a newer external head by itself.

Starting with 015, attest on each new operator connection in a separate
read-only transaction before writing on that connection. Commit closure
and reconnect for reopening. Only the exact registered actor of the
closed attempt can attest. All ordinary preflights and registry exports
stay denied. No live lease can be replaced. On expiry reacquire exclusive
secondary authority and close again for the same backup and actor with a
fresh nonce. A changed identity needs offline review. A failed open leaves
the gate closed. Keep external traffic disabled even after SQL opens until
publication, independent verification, acknowledgement and audit complete.

For a 014 snapshot verify its original 014 prefix, roles, manifest and dump
on a disconnected copy. Restoring to a separately created database without
--create does not restore its database ACL. Before access, revoke TEMPORARY
and CREATE on that destination database from PUBLIC as in 001_platform,
check identity mappings, and verify the corresponding prefix. Have the structural operator apply and verify the
reviewed forward chain on that copy before running the new adapter. Keep
the original archive unchanged. Never patch the registry or accept an old
answer. A previously closed copy retains the gate and lease checks.

1. Restore the exact exported database snapshot including the Sqitch
   registry. Reconnect as the backup login. Use a fresh UUID and a finite
   expiry of at most an hour. Commit this call alone.
2. Copy secondary objects into a fresh namespace. Re-read all bytes and
   compare SHA-256 and length against the frozen manifest. Report one
   verified descriptor per distinct content. Keep old paths private.
3. Reopen using the original frozen manifest, completion receipt and
   independent head. SQL requires a different transaction. Check the
   counters in the result. A failure rolls back every location and
   preserves closure. Renew an expired lease using another nonce.
4. Commit, publish the freshly exported high-water mark externally and
   acknowledge it. Review effective grants, outstanding reservations
   and quarantined catalogues before reconnecting consumers.

```sql
BEGIN;
SELECT api.restore_close(:backup,:nonce,:head_digest,clock_timestamp()+interval '20 minutes');
COMMIT;
BEGIN;
SELECT api.restore_open(:nonce,:manifest,:secondary_receipt,:registry,:verified_copies);
COMMIT;
SELECT api.registry_export();
-- Persist and verify the returned head on secondary storage before acknowledging.
SELECT api.registry_ack(:nonce,:new_digest);
```

Pass the `registry` object of the export directly. Its `format` is
`egi-registry/3`. It contains `high`, `enabled`, `grants`, `suppressed` and
`policy`. The latter maps catalogues to their current restriction version
and recoverable preparations to `true`. The digest covers this JSONB
value. Each member of `verified_copies` is a receipt from the
[storage protocol](sources.md) plus `content_id`. A missing copy fails
with `22023`, mismatched bytes with `22000`, changed digest, stale lease
or replay with `40001`.

Access can only shrink. Revocations and suppressions survive recovery.
Sessions, invitations and outstanding AI work are retired. Removed work
is trashed and mismatched catalogues are disabled until separately rebuilt
and reviewed by an operator. Approval and publication grants for machines
must be reissued deliberately. All public selectors are cleared and
cached projections invalidated. Use [publication](publication.md) to
review what may return to Map. A structural restore publishes nothing.

## Restore visitor collection separately

From 018 every successful `restore_open` turns off intake on every
catalogue and sets `new_service`, `general` and `attachments` to false.
All five ceilings reset to 1. The revision advances and the recovery
actor is recorded on existing intake settings. This applies even to a
current independent head and to an otherwise unchanged enabled catalogue.
`policy_version` and the independent registry do not encode these settings.
Old status codes are invalid. Unsettled files enter quarantine.
Reconcile them separately. An admitted acquisition remains subject to
availability and disclosure checks. No prior public release is activated.

For a 013–019 backup restore offline on a new isolated target. Verify
the recorded prefix, restore the reviewed bindings, upgrade through 020
and compare [the installed build](../operations/build.md) before calling
the 018 close/open protocol. Keep consumers disconnected throughout.
Rehearse with the original manifest and the current independent head.
Never fabricate missing registry entries for newer resources. Stop if
lease, identity, manifest, current policy or copy checks fail. Preserve
the old target for rollback. An already opened pre-018 restore needs a
fresh isolated recovery on the reviewed prefix before traffic.

After a durable acknowledgement, audit and operator approval, open a
new broker session. A verified catalogue manager reviews the current
`visitor_policy`, chooses explicit new ceilings and records a reason.
For example, to enable general reports without uploads, in one write transaction

```sql
SELECT api.visitor_configure(:catalogue,:revision,
  '{"general":true,"reports_hour":10}'::jsonb,'Reviewed after recovery');
SELECT api.intake_setting(:catalogue,true,'Reopen general reports');
```

Enabling intake also permits eligible listing reports. Keep the master
switch closed if these are unwelcome. New services, uploads and all other
limits require separate explicit review. Check the actor, reason and
post-change policy. Users need new sessions. See [return values](receipts.md)
and [registry contention](sources.md).

## Inspect and retire expired data

Use a separate registered `egi_maintenance` login. Start in dry-run mode.

```sql
SELECT * FROM api.role_audit();
SELECT * FROM api.operations_queue(50,0);
SELECT api.maintenance_sweep(100,false);
SELECT api.maintenance_sweep(100,true);
```

An empty audit is expected. Investigate mixed, indirect, privileged or
unbound or unregistered logins and direct table or column grants before opening access.
The login test includes additional memberships outside EGI, even for
editors and brokers, which do not have service registrations.
The paged queue exposes identifiers for incomplete intents, backups,
registry updates, budget reservations and quarantined catalogues. It
contains no submitted contact details or evidence.

The sweep applies the limit independently to each category, skips rows
locked elsewhere and records applied counts. Recheck until the dry run is
empty. Request bindings expire after a day. Intake contact details expire
after 90 days. Geocoding cache entries use their individual expiry.
Terminal AI inputs and redaction spans are cleared after 30 days.
An expired dispatched job becomes uncertain and retains its budget
reservation for [manual reconciliation](ai.md). A sweep never deletes
original documents, financial events, observations or editorial history.
