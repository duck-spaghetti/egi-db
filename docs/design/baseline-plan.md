# A clean database for Community, Map and importer

**M2.4 · proposal for discussion.** This is a local design based on
`5932cbe`. The installed [Sqitch plan](../../sqitch.plan) still has 93
changes. There is no new database, executable SQL contract or consumer
release yet. The next decision is the definition of done and execution
budget for the database provider.

[Consumer assessment](baseline-consumers.md) · [Table candidates](baseline-tables.md)
· [Transport SQL and example](transports-plan.md) · [M2.3 design](schema-design.md)

## Recommendation

Build the final definitions on empty PostgreSQL/PostGIS, using **13 Sqitch
changes for 12 application schemas**. Preserve the eleven M2.3 owners and
add `transports`. Keep `cards` as the shared typed description of organizations,
locations, addresses, services and site bindings. A card is an aggregate.
A catalogue owns editorial identity and publication. Use one canonical
process for the new Community and importer. Map reads the same activated
release as Community visitors. Scheduled departures have an independent
lifecycle in the same database.

| Option | Benefit | Cost |
| --- | --- | --- |
| Consolidate the existing SQL by file order | Keeps many names and fixtures initially | Carries forward duplicate Community processes, intermediate states and incompatible identity rules. |
| **New baseline with explicit consumer adapters** | Tests the chosen final model directly and lets each team work against one reproducible build | Requires new fixtures and coordinated SQL changes in both sibling repositories. |
| New baseline plus compatibility views | Allows selected old readers to migrate gradually | Cannot infer a catalogue from a territory or represent scoped moderation faithfully for old writers. Adds a second contract to maintain. |

Recommend the second option. Preserve the old installation for comparison
and recovery. Its role is separate from the new API. For any proposed alias
require a caller, a removal criterion and a test. Keep imports, detailed
vocabularies and runtime identities separate from structural deployment.

## Proposed Sqitch progression

Each row becomes one self-contained transaction per script under `deploy/`,
`verify/` and `revert/`. No `\ir`. Give each change the listed direct
prerequisites, grant its own operations and test denials immediately.
Within a file group definitions by responsibility, then constraints,
indexes, commands, grants and comments. Keep transitions out of the DDL.

| Change | Requires | Main result and first proof |
| --- | --- | --- |
| `001_platform` | — | Check a fresh target and required versions. Set up PostGIS, pg_trgm, common namespaces, role foundations and default denials. Verify ownership and hardened paths. |
| `002_access` | 001 | Human and machine actors, sessions, capabilities, privacy and policy. Prove purpose, scope, expiry and revocation. |
| `003_transports` | 002 | Create `transports` and six `api` functions. Run both feed fixtures, transaction, privilege and recovery cases independently of the directory. |
| `004_sources` | 002 | Acquisition, evidence storage, registry, recovery and retention. Exercise authorized reuse, replay and suppression. |
| `005_references` | 004 | Geographic and address references, taxonomy and i18n foundations. Activate a reference build independently. |
| `006_cards` | 005 | Typed revisions, addresses, provider, service/site details, schedules, translations and classifications. Round-trip a remote and a multi-site offer. |
| `007_preparation` | 006 | Versioned inputs, assertions, recipes, choices, sync and recovery. Replay a run, reject stale changes and preserve partial selections. |
| `008_ai` | 007 | Scoped requests, leases, budgets and proposals. Refuse unauthorized dispatch and double charge. |
| `009_catalogue` | 007 | Catalogue setup including Segnalazioni, adopted subsets, listing identity, support and deduplication. Prove independence across catalogues. |
| `010_moderation` | 008, 009 | Reports, geographic review, changes to inputs, decisions, withdrawal and attribution. Test fan-out to inboxes and autonomous listing updates. |
| `011_publication` | 010 | Freeze dependencies, compare, approve, activate, invalidate and restore by republication. Interrupt activation and verify the previous state. |
| `012_readers` | 011 | Scoped `api` projections for Map and Community, history, administrative events and read-only `hsds`. Verify coherence and current redaction. |
| `013_operations` | 003, 012 | Registry recovery, purge and repair entrypoints, effective privilege audit and whole-build checks. Verify revocations survive restore. |

This revises the [earlier order](catalogue-transition.md#proposed-installation-order).
Acquisition and archive share `sources`. Geographic review joins moderation.
AI has an explicit change. The two timetable reads require no catalogue or
spatial join. Their lineage is the feed, capture digest and manifest version.
This allows the first three changes to be tested before building the rest.

Resolve cross-domain constraints in the first change with both endpoints.
For example `007` links card choices to assertions and `010` links reviewed
geography to bindings. Add object-specific grant checks with their providers.
Keep commands unavailable until every authorization and validation dependency
exists. Deliver a runnable checkpoint after each triplet. Verify the proposed
order with native execution and the registry before freezing it.

### How to replace the plan safely

Develop the new plan with distinct Sqitch project identity and an explicit
empty-target check. Reuse root layout and the [plan reader](../../scripts/plan.py)
on the new development branch. Preserve a pinned, independently runnable
historical checkout with its original project, plan, triplets and tests.
Do not mix registries, edit released triplets in place or mark changes
deployed based on object names. A rebuild of any retained environment
requires a separate [recovery decision](../operations/structural-recovery.md).

Map the [old checkpoint tests](database-redesign.md#compatibility-gates-before-adoption),
inventory inputs, CI and operational scripts to the correct plan. Keep old
003, both 082 entries, missing geographic provider, 110 and upgrade coverage
on the historical plan. Test new named checkpoints, missing dependencies and
populated revert refusals. Inspect grants, indexes, triggers and dependencies
beyond the 880 mapped objects. No installed object is authorized for deletion.

## Proposed handoff and evidence

1. **Database first.** For each [scenario](baseline-consumers.md) supply a
   versioned SQL signature, caller role, scope, input, result, failure,
   replay and transaction example. Bind to a local revision and Sqitch
   change. Provide synthetic fixtures and executable smoke tests usable by
   both teams without sibling checkouts or private captures. Include fresh
   setup, minimal role bootstrap and reset instructions for disposable use.
2. **Prove the build.** Compare two independent clean inventories, exercise
   native SQL and Sqitch deploy, verify, revert and redeploy on isolated
   targets. Exercise populated refusals, concurrency, denial, recovery and
   disclosure tests with actual runtime roles. Use the [configured checks](../development.md#owning-check-profiles)
   and update guides, contracts, usage evidence and inventory with each
   migration. Measure changed paths against the reference on equal fixtures.
3. **Importer later.** Migrate sync, archive, reference activation, provenance
   and timetable loading first. Record normalized expected results and test
   replay, rejection, interruption and recovery. Keep existing readers viable.
4. **App later.** Migrate new Community, shared sessions, Map and timetable
   readers. Run both feeds and the same catalogue through ingestion, review,
   activation, read, correction and rollback. Only this integrated result
   establishes replacement. Retire the old workflow after its shared
   dependencies and retained evidence are accounted for.

A database handoff can be ready before the integrated result. Its deliverable
is a reproducible build with tests and an exact revision. A live shared
development database would need its own target, lifetime and access agreement.

## Decisions for the next discussion

- Confirm the proposed progression, default Map catalogue selection and
  [transport interface](transports-plan.md). Decide whether to defer the
  reserved `api.export_manifests` table, the only proposed change here to
  the M2.3 KEEP set. Retain the [other retirement gates](schema-transition.md).
- Define pass criteria for every provider scenario, permitted intentional
  differences and performance limits using measured fixture sizes. Choose
  the HSDS version and scope before promising conformance. Define which
  failures block provider handoff and which need later consumer integration.
- Agree the local task set, review checkpoints and execution authority.
  Suggested checkpoints are 001–003, 004–008, 009–011 and 012–013.
  Persist only within approved work. Start with **one 90-minute window
  total**, one disposable cluster at a time, at most two full suite runs
  and at most three failed attempts on the same blocker. Use focused tests
  between full runs. Stop at the first limit, scope decision or unsafe
  target. Never relax checks to fit the budget.
- Save the revision, checks, failures, elapsed time and next task at each
  stop. Do not restart automatically. This is a work limit, not a guaranteed
  spending or token ceiling. No persistent run has started.
