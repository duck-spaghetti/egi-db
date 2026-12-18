# Structural recovery and target safety

These are operating boundaries, not authorization to act on a retained target.
Identify the owning assignment, target, operator and approved lifecycle first.
The [development guide](../development.md) covers disposable verification;
[canonical operations](../contracts/operations.md) cover editorial revision work.

## Separate the operations

Sqitch deploy/verify/revert governs structure. Source acquisition/data bootstrap,
canonical revision save/review/publication and publication recovery have different
contracts and grants. An editorial restore creates a new revision with retained
origin/history and requires fresh review/publication. Sqitch revert can destroy
structure or refuse retained data; it is not a substitute for editorial restoration.

Keep immutable released migrations and add dependency-ordered changes. The initial
four-change rebaseline was explicitly authorized once before the first release;
it provides no in-place upgrade of a populated old registry. Use the matching old
checkout only for an authorized disposable lifecycle, then a new empty target.
Never rewrite a populated registry to pretend different names were deployed.

## Identity and permissions

App users are not database owners. Canonical role-bound actors, verified moderator
sessions, local library sessions, intake, worker and retention callers have distinct
authorities. Read [access](../contracts/access.md), [local sessions](../contracts/local-preparation-sessions.md)
and [canonical operations](../contracts/operations.md) before configuring an identity.
A caller-supplied actor or generic session variable does not grant editorial power.

Controlled canonical writes use their required READ COMMITTED context and operation
locks; catalogue readers use their specified consistent read-only snapshot. Preserve
lock order and do not hold database transactions across external provider requests.
A stale-base conflict requires reloading/reviewing the changed state, not blind retry.
Idempotent receipt replay still rechecks the owning contract's current authorization.

Cluster-level roles and PostGIS may survive structural revert because other DBs
can use them. Preserve public-schema/TEMPORARY hardening; restore/template handling
must re-establish required privileges as the migration verification defines.
Populated rollback refusal is a preservation boundary, not permission to delete
rows, receipts, snapshots or originals to make a revert succeed.

## Retained environments

A historical test result neither identifies a running target nor authorizes its
mutation. Verify the selected server/database identity and the installed migration
plan under an explicit assignment. Production backup/recovery, retention execution,
shared-originals changes and M2b publication/restore remain separately scoped.
No scheduler, login, cleanup or deployment is configured by these documents.
