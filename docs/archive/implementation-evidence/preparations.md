# Retained implementation evidence: preparations.md

Source: database base 34ce935. These observations and candidate statuses belong to
their original targets; they are not current performance or deployment guarantees.
The [maintained contract](../../contracts/preparations.md) retains current responsibilities.

## Verification record — 2026-11-26

Native PostgreSQL 18/PostGIS disposable checks exercised migration deploy,
structural privilege/search-path verification, contract `17-preparations.sql` and
revert/redeploy. The fixture covers role/session isolation, read/edit/revoke,
uninvited Admin, exact BOM/emoji/CRLF round trip, invalid UTF-8 and text limits,
manual card idempotency, request replay/conflict, immutable old versions,
cross-workspace IDs, atomic rollback, quote mismatches, stale edits and owner freeze.

The full regression result is recorded with the ticket commit. The installed
Sqitch executable references an absent Homebrew Perl interpreter, so native psql
executes the actual plan SQL in order: Sqitch CLI/registry compatibility remains
unverified. This does not claim a shared/production deployment or live-provider test.

Final EGI-100 check: all native SQL contracts `00`–`17`, canonical concurrency,
structural verification and full direct-psql revert/redeploy passed twice. Diff
self-review covered the approved access matrix, server-side identity, isolation,
CAS/replay and immutable evidence. The whole-set independent review remains at
the combined milestone boundary; the ticket is not user-accepted or Done.

Final EGI-101 check: native SQL contracts `00`–`18`, canonical concurrency,
structural verification and complete direct-psql revert/redeploy passed twice.
The runner's summary string still says `00–17`; its enumerated files and lifecycle
include `18-preparation-history.sql` in both cycles. Sqitch CLI remains unavailable
for the interpreter reason above. Self-review covered locks, role isolation,
retention guards, idempotence, immutable history and deletion independence. Job
late-result integration remains explicitly assigned to EGI-103.

Historical wording: It is additive to B3.1 candidate 013; this is a candidate milestone
branch, not an accepted release or deployment to a shared database.

Historical wording or observation: Job candidate selection arrives in
  the durable-job/result-application tickets; non-NULL job IDs currently fail closed.
