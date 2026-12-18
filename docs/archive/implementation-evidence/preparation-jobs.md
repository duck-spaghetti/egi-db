# Retained implementation evidence: preparation-jobs.md

Source: database base 34ce935. These observations and candidate statuses belong to
their original targets; they are not current performance or deployment guarantees.
The [maintained contract](../../contracts/preparation-jobs.md) retains current responsibilities.

## Verification — 2026-11-26

Synthetic native contracts 20 and 22 cover role isolation, public eligibility,
Unicode phone/email and source-metadata redaction, pre-dispatch recovery,
post-dispatch uncertainty, request coalescing, single dispatch, usage replay/conflict,
original-month settlement, revocation before/after dispatch, owner deactivation,
false quotes, cancellation/heartbeat recovery and late completion after private purge.
Candidate tests exercise explicit creation, repeat selection and updates that
preserve manual/cleared fields while applying untouched data.

Shell contract 21 uses two real transactions on independent workspaces competing
for the same month: one USD 6 reservation succeeds, the other is refused under the
USD 10 cap. This demonstrates concurrent ledger serialization, not a paid request.
Full-regression and lifecycle results are recorded with the ticket commit. Sqitch
CLI/registry remains unverified because its installed Perl interpreter is absent;
direct native psql executes the actual deploy/verify/revert scripts instead.

Real-provider performance, exact model/prompt/token bounds, reviewed corpus,
credentials and supervised worker installation remain later app/evaluation work.
The SQL fixtures' names/prices/token counts are synthetic and authorize no dispatch
outside their disposable database.

Final EGI-103 evidence: all SQL contracts through 22 (21 is the budget shell
contract), structural verification, both canonical/budget concurrency checks and
full native direct-SQL revert/redeploy passed twice on the final changed state.
Self-review covered worker role/lease authority, lock order, integer accounting,
privacy/redaction, immutable configuration, cancellation/retention and candidate
CAS/idempotence/manual-field preservation. Independent combined review and human
acceptance remain pending; no real OpenAI request was executed.
