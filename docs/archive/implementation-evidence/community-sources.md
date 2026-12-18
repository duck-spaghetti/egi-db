# Retained implementation evidence: community-sources.md

Source: database base 34ce935. These observations and candidate statuses belong to
their original targets; they are not current performance or deployment guarantees.
The [maintained contract](../../contracts/community-sources.md) retains current responsibilities.

Verification on 2026-11-26: native PostgreSQL/PostGIS contracts `00`–`19`, structural
verification, canonical concurrency and full direct-psql revert/redeploy passed
twice. Contract 19 checks moderator registration/Admin admission, replay/conflict,
unknown/raw-content keys, non-invented license, server codes, immutable decisions
and unchanged capture/publication/intake state. Self-review covered identity,
privileges, closed metadata and transaction boundaries. Sqitch CLI/registry was
not exercised because its installed Perl interpreter is absent. No shared database,
real login, scheduler or provider call was changed.

Historical wording or observation: This ticket records the decision only. EGI-106 adds authoritative publication
checks for Community-materialized assertions, including later evidence reuse and
restore. Until that integration exists, this is not a claim that new Community
publication is enabled.
