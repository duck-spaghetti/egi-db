# From a source to a verified receipt

[Home](../README.md) · [Storage model](../domains/sources.md) · [SQL index](../database/inventory/inventory-api.md)

[Visitor uploads](visitors.md) stay in private quarantine until a moderator admits one file. Reserve the visitor/ storage namespace for this protocol.

## Register an origin

A verified editor or a registered `egi_importer` or `egi_evidence_writer`
can call `api.source_register(:request_uuid,:metadata)`. Supply `name` and
`source_kind` with optional publisher, homepage, license and attribution.
Identical normalized metadata under one actor and key returns the original
source UUID. Changed input raises `40001`. The creator receives source
rights. Use `api.source_list()` to inspect visible metadata. Only an admin
calls `api.source_admit(:source,'verified terms')`. The first decision
is immutable. Neither registration nor storage implies admission.

## Commit before I/O

The importer uses a registered `egi_evidence_writer` with `edit` and
`evidence` on this source. Treat descriptors and attestations as private.
A `:value` is a bound parameter from the caller. For the two-byte example
compute `:sha` over the exact stored bytes.

```sql
BEGIN;
SELECT api.evidence_begin(:source,:request,jsonb_build_object(
  'operation','original','resource','monthly-guide','sha256',:sha,
  'byte_length',2,'media_type','text/plain','acquired_at',NULL,
  'provenance','{}'::jsonb));
COMMIT;
```

Persist the returned operation UUID. Resolve a pending intent with
`api.evidence_status(:operation)`. Upload conditionally, reread and
verify the digest and byte length. ETag alone cannot verify the content.
The database checks the supplied receipt. It cannot inspect object storage.

```sql
BEGIN;
SELECT api.evidence_finish(:operation,jsonb_build_object(
  'region','test','bucket','private','key','fixture/original',
  'sha256',:sha,'size',2,'media_type','text/plain'));
COMMIT;
```

The receipt identifies the operation, acquisition, content and optional
extraction. A new request means a new observation. Identical retries
recover the intent and receipt. Different input under the same key
fails with `40001`. Finishing before the intent commits raises `22023`.
A conflicting digest, size, media type or storage location raises `22000`.
An unknown acquisition time stays null and blocks routine disposal.

For an edition member add `edition` with `delivery` UUID, `member` string,
`format` (`csv` or `json`) and `encoding` (`UTF8` or `LATIN1`). A verified
original is independent of parsing success. To append an extraction send
a new request whose body includes `operation` set to `extraction`,
`acquisition_id`, `method`, `version` and `configuration` object.
For new intents, `member`, `method` and `version` must be nonblank JSON
strings. A numeric version or an object in a text field raises `22023`
before storage access. Replaying a previously recorded intent with the
same authorized actor, request and body still returns its operation ID.
Commit, call `api.evidence_step(:operation,'running')`, process and
finalize with the derived descriptor. Record only a safe failure code,
for example `api.evidence_step(:operation,'failed','parsing')`.
Retry a failed attempt with a new UUID on the same acquisition.

## Registry ordering and retry

Use [typed receipts](receipts.md). A writer can handle a
[direct editorial original](editorial.md) without invoking an importer job.
Separate human moderation, producer, storage, backup and maintenance logins.

Acquire the registry fence before a coordinated privilege loss. Begin
with the correct verified session or registered principal. Touch one scope
per command. For bulk work acquire resource locks in a stable order.
Never make an external request while holding SQL row locks. Commit the
intent before the external write. Keep the same request and descriptor
until the outcome has been reconciled.

Every acquisition of the transaction fence `(704,1)` is nonblocking in
018. Exclusive callers are registry begin and acknowledgement, revocation
and policy-loss triggers, backup start and recovery close/open. Shared
callers include export, retention planning, evidence completion, visitor
admission and release activation. This avoids waiting on a coordinator
that needs an already locked identity, grant, catalogue or intent.

On `40001 registry_busy` roll back the **entire** transaction, release locks,
check the independent pending marker and retry with bounded backoff in a
new transaction. Reverify session, target, grants and current revision.
A coordinator must reconcile any durable pending marker before replacing
its nonce. On writer retry inspect `evidence_status`. A pending operation
can finish against the existing verified object. A completed operation
must match the original descriptor. A committed revocation can produce
`42501`, which stops the attempt. A rolled-back revocation leaves authority
unchanged. Do not equate `40001 stale_version` with contention or handle
`40P01` as the expected path. Escalate an unexpected deadlock with the
transaction order and sanitized diagnostics.

## Resolve, retain or suppress

- `api.evidence_read(:source,:observation)` returns the **original**.
  Supply the exact third extraction UUID for a derivative. A verified
  editor or an importer also needs source `evidence` permission. Return
  authorized bytes to the caller. Never return the descriptor to a browser.
- `api.evidence_alias(:source,'CM',:key,:observation,:extraction)` pins
  the historical mapping under `manage`. Omit the last two parameters to
  look it up. Null means unmapped. An unavailable mapped object cannot
  authorize reacquisition.
- `api.evidence_use(:source,:observation,'hold','case-1')` retains a use.
  Repeat with `true` as the fifth argument to release it under `manage`.
  One active claim exists per kind and reference. Membership is internal.
- `api.retention_plan()` is a dry run for backup or maintenance.
  Unknown timing, unclassified use, shared bytes, current uses, active
  backups, suppression or a use or acquisition within 90 days block
  ordinary disposal. A pending backup protects everything. There is no
  automatic deletion of originals.

## Back up and coordinate losses of authority

Use a distinct registered `egi_evidence_backup` login. Commit
`api.backup_begin(:expiry)` first. Start `REPEATABLE READ`, call
`api.backup_manifest(:backup)` and export the same snapshot with
`pg_export_snapshot()`. Keep the transaction alive during the dump.
Commit after successful export. Complete the verified encrypted copy
and record `api.backup_finish(:backup,:manifest,:secondary_receipt)`.
A changed frozen manifest fails with `40001`. An interrupted set stays
protective until reconciled.

After an acquisition or backup exists, mark the independent secondary
head pending **before** revocation, disabling a principal or suppression.

1. With the verified editor or authorized service, start a transaction
   and call `api.registry_begin(:nonce)`. Apply the authorized mutation,
   for example `api.evidence_suppress(:source,:observation,'withdrawn')`
   as source manager. Commit. An unfenced loss fails with `55000`.
2. As backup operator, fetch `api.registry_export()`. Store the registry,
   digest and nonce under the secondary lease. It records enabled actors,
   effective grants, suppressed acquisitions and the last event number.
   A pending head blocks another loss until reconciliation.
3. After the secondary publication, call `api.registry_ack(:nonce,:digest)`.
   On disagreement re-export before acknowledging. Reconcile a secondary
   pending marker even if the SQL transaction aborted or produced no event.

The restore process treats this registry as a ceiling on recovered rights.
Keep clients disconnected throughout [structural recovery](../operations/structural-recovery.md).

## Restrictions after backup

An unexpired backup also protects each included catalogue and preparation.
Use the same pending marker and `api.registry_begin` in the transaction
that changes visibility, protects contacts or trashes the preparation.
An unfinished backup protects all resources. The registry records policy
versions so [restoration](operations.md) can quarantine a catalogue
whose saved data predates a new restriction. A busy registry lock raises
`40001 registry_busy`. Roll back and retry the transaction as described
above. A pending previous event raises `55000 registry_pending` and needs
reconciliation. A protected write without its transaction fence raises
`55000 registry_fence_required`. Use a new nonce for a new operation.
Never reuse an acknowledged marker.
