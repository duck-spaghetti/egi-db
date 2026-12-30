# Retained implementation evidence: sync.md

Source: database base 34ce935. These observations and candidate statuses belong to
their original targets; they are not current performance or deployment guarantees.
The [maintained contract](../../contracts/sync.md) retains current responsibilities.

Verification on PostgreSQL 18.3/PostGIS 3.6: full deploy/verify/contracts/concurrency
and revert/redeploy through 007 passed; importer native cases additionally cover
approved/unreviewed/rejected/draft/hidden/distinct/obsolete identity boundaries,
private contacts and taxonomy scoping. The app's separate native harness verifies
reader isolation and fragment refresh while the core snapshot is still cached.
The production owner choice C and external delivery remain separate.
