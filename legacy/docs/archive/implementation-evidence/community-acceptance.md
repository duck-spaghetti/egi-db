# Retained implementation evidence: community-acceptance.md

Source: database base 34ce935. These observations and candidate statuses belong to
their original targets; they are not current performance or deployment guarantees.
The [maintained contract](../../contracts/community-acceptance.md) retains current responsibilities.

Verification on 2026-11-26: contract 25 and change 020 deploy/revert/verify passed
in the focused cluster. The full native runner then passed every SQL contract
through 25, all three existing concurrency checks, all structural checks and a
full reverse/redeploy cycle, repeating contracts after redeployment. The runner's
final label still says 'through 24'; its glob included the new contract 25.
Self-review covered private/immutable boundaries, source lineage, selected-fact
binding, canonical ownership and separate publication. Combined independent review
and integrated application/provider acceptance remain pending.

Historical wording or observation: The installed Sqitch CLI remains unavailable (missing Perl interpreter); native psql
runs the actual deploy/revert/verify SQL on disposable PostgreSQL 18 clusters.

Historical wording or observation:  All SQL contracts through 26,
structural checks, all three concurrency checks and full direct-SQL lifecycle passed
twice. The historical runner's success label still says through24; its glob includes
25/26. Sqitch CLI remains unavailable; no populated database was changed.

Historical wording or observation: ; all SQL contracts through27, concurrency and direct
SQL lifecycle passed twice.
