# Definition of done for the new database

**Proposal for approval · local planning only.** Builds on the
[13-change plan](baseline-plan.md), [consumer scenarios](baseline-consumers.md),
[table candidates](baseline-tables.md) and [timetable contract](transports-plan.md)
at `e12fe47`. The proposed 300-minute limit replaces the initial estimate.
Implementation starts only after approval of the specification and local task set.

## What qualifies for a merge recommendation?

A developer can check out one revision, build an empty database, exercise all
three consumers' contracts with synthetic data, and understand the system by
reading the documentation alone. The result includes a local merge proposal
against a freshly fetched `origin/dev`, evidence and local tickets for each
sibling repository. No push, PR publication, merge, deployment, retained data
access or edits to either consumer are included.

**Ready for database review** requires all D1–D8 checks below. Otherwise
deliver a **blocked draft** with exact gaps and a restart point. A green
database review establishes the provider contract. Switching the applications
requires a later integrated test on the same three pinned revisions. Until
then keep existing deployments on their current database and project identity.

### D1. Installation and recovery

- Build the [eleven agreed schemas](schema-design.md) plus `transports`
  for a total of 12 schemas in 13 self-contained Sqitch triplets,
  without `\ir`.
  Account for the disposition of each candidate table. The count of 171
  assumes deferral of `api.export_manifests` and is an estimate.
- Use a new project identity. Reject existing application objects and foreign
  registries on initial setup. Permit valid continuation of the new plan.
  Preserve the 93-change history and its checkpoint tests in a reproducible
  revision. Record the old revision and recovery commands.
- Verify every prefix on an owned disposable target. Exercise the full native
  SQL path separately from Sqitch deploy, verify, revert, redeploy and verify.
  Compare two independent clean builds including keys, routine definitions,
  ACLs, triggers and extension versions. Explain any normalization of metadata.
- Interrupt deployment, resume, exercise populated revert refusals and prove
  retained fixture rows and registry state survive the refusal. Rehearse
  document and registry recovery with synthetic material. Distinguish structural
  recovery from republication. Keep source loading out of structural setup.

### D2. Functional coverage

Use a checked matrix with one row per [consumer scenario](baseline-consumers.md).
Include old caller and revision, change, exact new SQL signature and role,
fixture, expected result or SQLSTATE, test name and observed outcome.

| Coverage | Required proof on PostgreSQL/PostGIS |
| --- | --- |
| C1–C7 · Community | Empty and partial preparations, shared evidence and exact versions, recipes, corrections, budgets, attributed history, protected intake, multi-inbox routing, deferral and stale decisions. |
| M1–M5 · Map | Explicit catalogue selection, same released data as Community, independent preview, coherent snapshots, same-site filters, multilingual content, privacy, cache invalidation and exact transport reads. |
| I1–I6 · importer | Versioned sync, selective failure and retry, links and withdrawals, confirmation tokens, reference activation, archive receipts, recovery and both feeds. |

All 18 scenarios need positive and adverse SQL examples. Mark file, HTTP and
UI steps as consumer obligations with a ticket. Replay the [two-catalogue
example](catalogue-model.md#what-changes-for-a-moderator) as one connected
test from acquisition to restored publication. Include a third source, a
rejected duplicate, lost support, a late protection and unchanged South.
Exercise organization-only adoption and a remote service. Check read-only
HSDS projections, identifiers, closed references, redactions and exclusions.
Keep formal serializer certification outside this provider release.

Reconcile the 880 mapped objects and refresh the 423 sampled references
against the actual input revisions. Resolve the 23 usage unknowns and
27 active omissions before changing their providers. Require a tested
successor or an explicitly approved retirement with evidence that no shared
operation is lost. Preserve historical evidence. Missing usage evidence
alone never authorizes removal.

### D3. Transport parity

Execute the [native database cases](transports-plan.md#evidence-and-proposed-tests)
in this repository using local fixtures. D3 covers SQL behavior and parity.
Compare both SQL result sets with expected rows derived independently from
the shared SQLite fixture and synthetic NeTEx conversion. Test duplicate
IDs across feeds, current and future versions, no-boardings trips, empty
labels, 0, 1441, 1510 and 2879, invalid values, absent version versus zero
rows, conflicting and reordered replays, partial commit and concurrent reads.
Prove the old version stays queryable throughout. Supply runnable examples
for all six functions. For the remaining file, calendar, realtime and
consumer integration cases, D7 requires explicit test instructions and
expected outcomes in the sibling tickets, including manifest ordering,
promotion and two-pointer rollback. Running those tests with the new
adapters is required at consumer cutover, outside this database review.

### D4. Permissions, concurrency and failure

Test the effective login roles, inherited privileges and denied paths.
Cover every public entrypoint with an allowed actor and a forbidden role or
scope where applicable. Deny direct private table access. Check hardened
search paths, expired sessions, revoked grants, forged identifiers and
cross-catalogue reads. Compare public, preview, history and restored outputs
after applying a contact or site restriction.

Use separate connections and explicit synchronization for competing writes,
duplicate adoption, stale confirmation, budget reservation, activation and
transport replay. Assert the winning state, loser result and absence of
partial writes, leaked data or spurious counters. Require reproducible tests
without live feeds, private files or external paid services.

### D5. Reproducibility and performance

- Pin the candidate revision, tool versions, fixture sizes, hardware context,
  commands, elapsed times, test counts and failures. Require zero failed,
  blocked or skipped mandatory checks. Run `quick` and the full `integration`
  profile on the final candidate. At `e12fe47`, `complete` executes the same
  checks as `integration`. Recheck that equivalence before avoiding duplicate
  runs. Run inventory drift and documentation checks on the final state.
- Measure import, replay, activation, Map summary/detail, address lookup and
  timetable queries. Compare equivalent work with the old SQL or SQLite
  reference on the same machine and data. For new operations publish absolute
  results. Record separate cold and warm runs, query plans, storage and row
  counts. Measure bulk work three times and hot reads at least 30 times after
  warm-up. Report bulk median and read median and p95.
- Proposed synthetic scale is 10,000 services including multi-site offers,
  100,000 trips and 100,000 departure groups per feed. Test stop lists of
  1 and 40 and batches of 500 trips. These sizes are test inputs, not production
  capacity claims. Investigate any repeatable regression above 20% on equivalent
  work. Resolve or obtain an explicit exception before recommending merge.
  A timeout, unbounded result or unexplained full scan on selective large
  lookups blocks readiness.

### D6. Documentation as an Obsidian vault

Open `docs/` directly as a vault. Start at `docs/README.md` with an Italian
entry path and equivalent English navigation. Keep technical definitions
in English and maintain the bilingual architecture and repository READMEs.
No plugins, database access, sibling checkouts or source browsing should
be needed to understand the model.

Use [Diátaxis](https://diataxis.fr/) to separate the guided example,
task guides, reference and design explanations. Prefer [Markdown note
links](https://help.obsidian.md/links) and [Mermaid diagrams](https://help.obsidian.md/advanced-syntax)
with a short text explanation. Keep active navigation within the vault.
Generate a navigable glossary inside `docs/` from the single maintained
`GLOSSARY.md` at the repository root. Check parity and link every glossary
reference in the active vault to the internal copy. Verify that every term
and its related domain are reachable without leaving the vault.
Use stable unique filenames for objects and routine overloads. Avoid
HTML-only anchors for essential navigation. Keep proposed and historical
records clearly labelled and separate from the current contract.

| Note | Required contents |
| --- | --- |
| Start and repository map | How to build, test and recover, where each directory fits, glossary, role matrix, migration order and consumer journeys. |
| Domain | Purpose, boundaries, entity-relationship diagram with cardinalities, lifecycle, invariants, incoming and outgoing dependencies and an example. |
| Data dictionary | One navigable note per application table and view. Explain row meaning, keys, columns, units, nulls, constraints, indexes, triggers, retention, privacy, readers and writers. |
| SQL reference | Discover every routine by signature. For each consumer operation document role, transaction, input, output, errors, replay, example and affected objects. |
| Workflows and decisions | Trace one example through related notes and back. Record reasons in ADRs. Separate installed behavior from proposals. |

Generate physical metadata from the deployed inventory and PostgreSQL
[object comments](https://www.postgresql.org/docs/18/sql-comment.html).
Keep hand-written rationale outside generated sections. Include no secrets
or private examples. Update docs in the same migration change. Check
deterministic regeneration, internal links, missing pages, diagrams, isolated
notes and agreement between contracts, examples, grants and actual SQL.

**Navigation test.** From the home note, reach each domain in at most two
links. With documentation alone, trace a changed timetable, reconcile two
sources, find who may read a protected field, restore a release and diagnose
a missing feed version. Record the paths and answers. Open the Markdown
in Obsidian on an isolated copy for a rendering smoke test when available. Report separately
what was checked statically and what was actually viewed.

### D7. Local development tickets and handoff

Write two local Markdown backlogs in the planning worktree. Each ticket owns
one repository and names its outcome, current call sites, pinned provider
revision and change, dependencies, exact SQL contracts, role, example,
adverse cases, executable acceptance test and documentation updates.
Cover the entire matrix, including optional and retired paths.

| Owner | Proposed ticket groups |
| --- | --- |
| `egi-importer` | Session and permissions bootstrap, sync and confirmation, evidence and recovery, ANNCSU and vocabularies, Community intake and provenance, transport backfill and manifest recovery. |
| `egi-app` | Sessions and AI, preparation and history, catalogue reconciliation, reports and releases, Map projections and privacy, feed-aware departures and caches, retirement of old routes and integrated acceptance. |

Provide the empty-build commands, minimal grants, shared data and expected
outputs with the database revision. Rehearse both teams' SQL calls from
a clean checkout using the declared tools. Order dependencies database,
importer, app. The final app ticket must exercise all three revisions together,
including cutover and rollback. Publish no tickets and leave the consumer
repositories unchanged.

### D8. Local merge proposal

Fetch `origin/dev` again, record its SHA and the candidate SHA, inspect the
whole diff and test the proposed merge result in isolation. If dev advances,
reconcile any material divergence before claiming the evidence still applies.
Include a draft PR title and body, breaking changes, scope, setup and recovery
instructions, test report, performance comparison, ticket links and known
limitations. Require a clean worktree, successful diff checks and independent
review of standards and contract fidelity. Reverify fixes. Unresolved data
loss, disclosure, correctness or mandatory test gaps block readiness.
A local recommendation grants no authority to publish or apply the merge.

## Optional recovery of trial catalogues

Prioritize r0.22 preparation bodies and supporting history, then the selected
`community.releases.items` snapshot with `catalogues.public_version` and
`pins.high` when originals are missing. See the [workspace layout](../contracts/community-workspace.md).
Keep a documented field map and loss report. If time permits, rehearse a
one-way conversion on synthetic fixtures to private drafts with stable
legacy aliases. Dry-run first. Require counts of accepted, rejected and
ambiguous rows, repeat without duplicates and publish nothing. Never infer
missing provenance, restore private permissions or revive old Community.
Report unsupported cases even if the converter is deferred. Historical
catalogue fidelity is optional. Safety of any supplied converter is mandatory.

## Budget and stopping rules

One proposed continuous local assignment with internal checkpoints, subject
to approval. The **300 minutes** include verification, rework and review.
The clock starts at implementation kickoff and does not reset on retries.
These allocations guide priorities and do not predict completion.

| Elapsed time | Target |
| --- | --- |
| 0–30 min | Pin inputs, preflight tools and fixtures, reconcile retirement decisions and record reference measurements. |
| 30–75 min | 001–003, access and transport parity. |
| 75–145 min | 004–008, sources, references, cards, preparations and AI. |
| 145–215 min | 009–013, catalogue, moderation, publication, readers and operations. |
| 215–300 min | Final database checks, documentation walkthrough, tickets, independent review, fixes and local merge proposal. |

Build tests, notes and ticket mappings alongside each change. Keep one
disposable cluster at a time. Use focused checks and at most two full suite
runs. After three unsuccessful attempts on the same blocker, record it
and continue independent work. Pause for a required decision or unsafe
target. Reserve the final minutes for safe shutdown and a handoff. At the
limit stop, report passed and blocked criteria, commits, elapsed time,
remaining tasks and the next command. No automatic restart or weaker tests.
This time budget does not guarantee a monetary or token limit.
