# What does a passing check mean?

[Home](README.md) · [Setup](development.md) · [Scenarios](transition/scenarios.md) · [Vault checks](documentation-map.md)

Start with [cluster preflight and installed-build comparison](operations/build.md).
Run the [configured commands](development.md) from the root of a clean
checkout. Keep the Git revision, tool versions, platform, elapsed time
and status of each check with the review. Include failures and skipped
or blocked work. The inventory, example index and plans are inputs. A
specific run establishes the result for its revision.

| Evidence | Proof |
| --- | --- |
| `quick` | Resolve the plan, tagged triplets and [module paths](sql-modules.md). |
| Native disposable test | Prefixes, clean lifecycle, post-deploy SQL behavior, negative assertions, registry-independent restore and synchronized sessions. |
| Sqitch disposable test | Actual registry, failed deployment, valid resume, verification, empty revert, redeploy, populated refusal, function trials, tag and rework replay. |
| `tests/contract/` | Fictitious logins and credentials, domain fixtures and a connected adoption, review, publication, correction and restoration. |
| `tests/clients/` | Independent connections, SQL examples, SQLite parity, recovery using a real dump and authorization boundaries. |
| Inventory | Normalized object identities, definitions, ownership, comments, keys, indexes, triggers, privileges and extension versions. |
| Vault and transition checks | Links, reachability, diagrams, role and glossary parity, object pages, dispositions and reproducible caller samples. |

The role checks complement positive assertions. They deny direct private
access and unauthorized entrypoints. A function invocation count establishes
execution, not successful semantics. Read the [scenario expectations](transition/scenarios.md)
and [consumer responsibilities](contracts/README.md) together.
External files, provider calls, UI, HTTP and cache promotion need later
acceptance with both consumer revisions.

## Editorial upgrade checks

The [020 change](repository.md) preserves the public SQL signatures and
grants. Read [the exact adapter tuple](contracts/access.md#adapter-preflight)
before running an adapter. Use the connected [scenario checks](transition/scenarios.md)
to distinguish a superseded simple listing, a detached input and a field
that was actually replaced. Run the populated Sqitch upgrade as well as a
fresh install. A new database alone cannot exercise the older decisions
that have no recorded basis. Check automation on a retained 018 attribution,
check mixed writers and withdrawn acquisitions across a partial draft,
and activate or restore a detached 019 decision whose only retained fields
are empty. Check that the incremental verify rejects a disabled activation
trigger even when no visitor report exists.
Both the direct intake and the separate working sheet require the current
approval of the exact version. Confirm that detached references are visible
only with the current preparation grant.

The review covered the [catalogue](contracts/catalogue.md),
[publication](contracts/publication.md), [readers](contracts/readers.md),
[moderation](contracts/moderation.md), [editorial](contracts/editorial.md),
[preparation](contracts/preparation.md), [sync](contracts/sync-json.md),
[source](contracts/sources.md), [receipt](contracts/receipts.md) and
[recovery](operations/structural-recovery.md) guides. The domain diagrams,
role matrix and storage dispositions still apply. The change uses existing
decision, support and alias links, introduces no stored relation and
grants no new consumer operation. The field and input history routines are
private to the database owner. The inventory records their dependencies.

## Reproduce the scale measurements

After [selecting the tools](development.md), run each command separately.
The last comparison needs the existing app interpreter with Psycopg 3.3.8
binary. No database verification profile installs it.

```sh
python3 scripts/probe.py --legacy tests/performance/legacy.sql
python3 scripts/probe.py tests/contract/actors.sql tests/performance/address.sql tests/performance/small.sql
python3 scripts/probe.py tests/contract/actors.sql tests/performance/directory.sql
"$APP_PYTHON" -B scripts/probe.py tests/contract/actors.sql tests/performance/timetable.sql tests/performance/compare.py tests/performance/predictions.py tests/performance/timetable-plans.sql
```

Compare the archived and current SQL against the same small directory
and address workloads. The four-offer summary includes the header
and counts in both cases. Check the printed summary size. In addition
to timing, the probes use PostgreSQL's bundled `auto_explain` module
on the private cluster to inspect nested queries from the Map, civic
number and timetable readers. A sequential scan of the targeted large
tables fails the probe. For timetables check both the unfiltered and
route-filtered cases after the client benchmarks. Expect 10, 400, 1
and 500 rows per feed. On the compacted 017 fixture, check that the
three departure scans use `departures_by_stop` on each feed. Keep this
instrumentation off while timing.

Use 10,000 services including multiple sites and
remote services for absolute import, adoption, publication and read times.
Include the authorized lineage and evidence reads on a single listing.
The same field history query also handles an entire release. On the local
10,000-service trial the generic plan estimated ten inputs and performed
94,008 primary-key lookups for absent predecessors. Planning for the actual
array and skipping absent predecessors reduced the second activation from
447 to 256 ms. Repeat all three activations and compare medians separately
from the instrumented run. This measurement is specific to the fixture.

For timetables, compare every field against SQLite for each feed with
100,000 trips, 100,000 groups and 800,000 minute values each. Include
1 and 40 stops and 500 trip IDs. Record actual inner query plans, live
and peak storage, row counts, the median of three bulk operations and
the median and p95 of 120 hot reads after warm-up.

Record first use separately. Cold here means the first invocation on a
backend. The operating system cache remains intact. For transport also
record the first lookup after connection preparation across 30 new
connections per feed. This single-reader control includes a prior batch.

For the first actual batch, use the two-reader experiment in
`tests/performance/predictions.py`. Start 120 new
pairs per feed and scenario. The first 500 IDs arrive immediately,
after a stop read or after both a stop read and a smaller forecast.
Compare the complete first and next mappings with SQLite. Include both
sends, synchronization, decoding and assembly. Report pair initialization
separately. No 500-trip lookup precedes the timed first batch.
Verify that failure on either session and an unavailable edition yield
no partial result. A second missing-edition error may appear in the driver
log while it drains both pipelines. Check the subsequent successful retry.

Compare equivalent work and
investigate reproducible regressions above 20%. These local timings do
not predict production throughput. Every benchmark discards its target.
