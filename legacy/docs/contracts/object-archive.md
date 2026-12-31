# Object archive and regional backup contract

Migrations 130–133 add private evidence identities, durable writes, usage/retention
and backup/restore coordination. They perform no network requests, provisioning,
corpus migration or deletion. Existing migrations and CM bytes are preserved.
Database owns this contract; importer owns S3/Restic I/O; app owns session/cache/HTTP.

## Identities and permissions

Contents identify bytes by sharing domain and SHA-256, with length checked for
collision. Acquisitions remain distinct source events. Extractions append immutable
method/version/configuration references. CM `(archive,source_key)` maps the historical
acquisition/extraction; appending another extraction does not move that alias or quote.
No files, storage credentials or arbitrary browser paths enter the new tables.

The trusted `egi_archive_writer` role may register verified objects, but has no
direct table access. It needs a registered enabled actor and preparation permission.
The browser operator uses `egi_library_operator` and B101 verification. Digests do
not grant access; reads reject foreign preparations without exposing evidence.
Database owners remain privileged administrators, as in the existing contracts.

## Write and read protocol

1. `begin_write(preparation,request_key,body)` authorizes edit and returns an intent.
   Commit before external I/O. Body pins domain/resource, expected-file state,
   original/extraction digests, method/version and optional source/time/context.
2. Importer conditionally uploads, rereads and compares bytes. ETag is not SHA-256.
3. `finish_write(intent,original,extracted)` requires matching verified descriptors
   and atomically creates acquisition, extraction, CM mapping, membership and
   declared use references. Same request/body replays; changed body conflicts.
4. `finish_extraction(intent,extracted)` requires `operation=extraction` and an
   authorized existing acquisition, appending only a version in the same domain.

Descriptors carry region/bucket/key/digest/size/media. `read_acquisition(preparation,
acquisition,extraction?)` rechecks access: explicit extraction means historical
version; omission returns the latest extraction alongside the original. `resolve_cm`
authorizes the alias and returns NULL only for an unmigrated key. A mapped but
unavailable object never authorizes web reacquisition or another edition.

## Uses and retention

`use_acquisition(acquisition,kind,reference,release=false)` tracks citation, decision,
conflict, derivation, publication, operation and hold. Sync registers supplied
quotations at finalization. `metadata.uses_classified=true` requires independent
trusted classification; absent quote count does not establish non-use.

`retention_plan()` is dry-run only. Eligibility requires known time, classified
uses, no active use/hold, and 90 days since the latest acquisition/use/release.
Pending backup fences protect all contents; completed unexpired sets protect
their dependencies, including shared originals and historical extractions.
Mandatory earlier removal is a separately authorized suppression flow. The private
30-day trash is unchanged. Lock `(130,1)` coordinates transitions; no purge is installed.

## Backup, revocation and restore

`begin_backup(expiry)` commits a pending fence before the exporter transaction.
In REPEATABLE READ, `backup_manifest(id)` freezes objects while the caller exports
the same snapshot for pg_dump. Keep the exporter alive through successful dump.
`finish_backup(id,manifest,secondary_receipt)` refuses a different frozen manifest;
only a verified complete encrypted secondary copy gets a complete receipt.
Interrupted sets remain protective until explicit reconciliation.

After archive data exists, grant revocation, actor disabling and suppression need
a secondary-first registry fence. Importer's RegistrySync marks the private
secondary head pending, calls `begin_registry_change(nonce)` in the permission
transaction and executes the existing mutation. Triggers retain relevant events.
`export_registry()` provides current suppressions, capability-specific revocations
still in force (excluding later regrants) and disabled
actors. The coordinator encrypts/publishes it before `acknowledge_registry(nonce)`
and before definitive success. Unfenced changes fail with
`archive_registry_fence_required`; mutation consumers must use the coordinator.
Crash/publish failure leaves recovery closed for explicit reconciliation.

The trusted restore runner uses a new isolated target, closes `restore_gate`,
fetches the latest secondary head and encrypted registry independently of the
old dump under a conditional secondary-head lease, verifies all recovered objects,
registers private recovery locations, reapplies permissions/suppressions and invalidates
local/editorial sessions. Only then is the gate opened. Missing/pending/changing
registry fails closed. Permission changes are blocked through the opening commit.
Recovery reads use the explicit recovered-file store without requiring the primary
region. No jobs, publication or operational service starts from restore.

## Evidence and limits

Native fixtures deploy an owned socket-only PostgreSQL cluster and test grants,
identity/replay/concurrency, retention, backup fencing and empty/populated reversal.
App integration adds actual writer/HTTP/cache and encrypted local backup/restore,
including a revocation made after the dump. S3 doubles do not prove Scaleway
compatibility; real corpus/retained deployment remain outside the local grant.
Populated structural reverts refuse rather than destroy evidence.
