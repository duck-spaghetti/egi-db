# Retained implementation evidence: preparation-source-facts.md

Source: database base 34ce935. These observations and candidate statuses belong to
their original targets; they are not current performance or deployment guarantees.
The [maintained contract](../../contracts/preparation-source-facts.md) retains current responsibilities.

## Evidence on 2026-11-27

Direct native PostgreSQL18/PostGIS deployment and structural verification passed on
an isolated Unix-socket cluster. SQL contracts include v1 immutable snapshots, v2
upgrade/replay/reopen, manual-origin checks, exact quotation validation, immutable
fact identity, duplicate/foreign fact rejection, reorder, undo across the upgrade,
old-client/stale-write failures and selective snapshots surviving private purge.
The submission concurrency fixture now uses v2 and proves one snapshot/attribution,
then two editors racing on one fact version leave only the first correction.

The complete SQL contract set and existing canonical/budget/submission concurrency
checks passed. Actual revert refused a retained v2 editorial snapshot; after removing
only the disposable fixture snapshot, revert/redeploy and structural verify passed.
The Sqitch CLI/registry was not exercised by these direct-psql checks (the existing
local Sqitch runtime prerequisite remains unavailable). The configured disposable
runner includes contract28 in both deploy cycles.

A transaction-local synthetic measurement on the same cluster averaged0.243ms for
20 v1 saves and0.462ms for20 two-fact v2 saves; one1,000-fact save took592.64ms.
These are warm database-function timings, not HTTP latency, percentile guarantees or
production capacity. Reproduce the optional measurement with psql variable
`measure_facts=1` on contract28; fixture values are synthetic. `keep_facts=1` retains
test data only for the disposable rollback-refusal check. Do not use either option
on a populated database. Final integrated performance and independent review remain
part of the whole milestone.

Contract29 reuses the complete contract20 job/ledger/redaction/selection lifecycle
with v2 instead of duplicating a fixture engine. It checks server identity assignment,
manual value/identity preservation on refresh, rejection of guessed protected text,
forged fact IDs, mixed versions and borrowed citation IDs. The complete28 SQL
contracts and three concurrency journeys pass. Actual024 rollback refusal for a v2
configuration,023 refusal for a retained snapshot, safe revert/redeploy and both
structural verifies pass through direct psql on a new isolated cluster. The unchanged
Sqitch CLI prerequisite/whole-milestone review limitations still apply.
