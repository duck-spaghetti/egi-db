# PostgreSQL proposal and transition checks

**M2.2 · historical assessment.** [M2.3](schema-design.md) supersedes these
owners, table estimates, derived workflows and [transition checks](schema-transition.md).
The matrix below remains the comparison at commit `481ac98`.

Start from the [agreed behaviour](catalogue-model.md).
Names, object boundaries and installation units below are proposals. The
[current SQL contracts](../contracts/README.md) remain in force. This design
does not authorize omissions, grant changes or replacement of any environment.

## How much changes?

| Measure | Current | Proposed baseline |
| --- | ---: | ---: |
| Application schemas | 14 | 13 |
| Tables | 229 | 167 modelled, plus one unresolved responsibility |
| Views and routines | 16 and 635 | Consolidate by operation. Final signatures and counts pending |
| Sqitch changes | 93 | 12 provisional installation units |

The table estimate counts **162 distinct qualified table targets** in the
[matrix](catalogue-matrix.csv) plus the five additions below. It excludes
`community.rules` pending investigation. Splitting private payloads, constraints
or recovery state into separate relations may increase it. No storage, speed
or migration savings have been measured.

### Proposed owners

| Schema | Tables today → proposed | Responsibility |
| --- | ---: | --- |
| `community` | 14 → 0 | Distribute r0.22 storage across the canonical owners below |
| `editorial` | 59 → 0 | Retire the earlier product. Transfer shared callers, checks and records |
| `preparation` | 41 → 24 | One library of versioned source cards, private drafts, history, grants, interpretation and jobs |
| `catalogue` | 0 → 20 | Membership, reconciliation support, reports, moderation queues and release selection |
| `sources` | 9 → 9 | Logical acquisitions, records, assertions and normalization |
| `evidence_archive` | 15 → 15 | Retained bytes, extraction, independent uses, suppression, backup and recovery |
| `data` | 25 → 25 | Typed service, organization, location, site and schedule payloads |
| `governance` | 27 → 27 | Revisions, resolution, field evidence, admissions, review, policies and publication decisions |
| `access` | 6 → 6 | Sessions, principals, invitations and request identity |
| `audit` | 2 → 2 | Durable events and public invalidation sequence |
| `geo` | 6 → 14 | Territory, coverage, observations, position jobs and site decisions |
| `address_catalog` | 4 → 4 | Staged reference builds, activation and address lookup |
| `taxonomy` | 11 → 11 | Classification and adopted vocabulary releases |
| `i18n` | 9 → 9 | Language, content and translation versions |
| `api` | 1 → 1 | Controlled projections and reserved export manifest |

A separate catalogue owner avoids making preparation changes global publication
decisions. Keeping the two Community stores would preserve incompatible identities.
Folding everything into one schema would also couple archive recovery, identity
checks and visitor access. A schema by itself grants no access.

### Keys and new relations

The following five additions make the missing relationships explicit.

| Proposed table | Identity and checks |
| --- | --- |
| `catalogue.adoptions` | Catalogue + preparation. Record adopted and candidate versions belonging to that preparation. Enforce the single protected Segnalazioni relationship in the catalogue creation transaction. |
| `catalogue.offer_assignments` | Catalogue + stable source card + decision. At most one current listing per source card in that catalogue. Retain superseded assignments. |
| `catalogue.release_entries` | Release + listing. Require the exact revision to belong to that listing and catalogue. |
| `catalogue.release_dependencies` | Release + entry + dependency type and key. Require immutable versions or frozen values, including site-specific references. |
| `governance.automation_policies` | Policy identity + version. Restrict sources, procedures, actors, territories and catalogues. Retain the evaluated policy on each automatic decision. |

Use `preparation.cards` and `card_revisions` for source identities and their
immutable descriptions. `versions` and `members` select the set per preparation.
Keep `data.services` for listings with catalogue ownership and one stable key
per listing. `governance.entity_revisions` and `working_heads` select working
content. Keep organization and location keys independently reusable.

Scope `governance.match_candidates`, `resolution_decisions`, `resolution_members`
and `identity_aliases` by catalogue for services. Distinguish rejected matches
from unlink decisions. `catalogue.support` binds the listing revision to all
contributing source revisions, including superseded evidence. `value_decisions`
and `value_evidence` in governance track actual choices down to field and
binding. A link to a source alone cannot justify every value.

`catalogue.release_inputs` fixes adopted versions per release. Store immutable
manifests in `catalogue.releases`. Governance records publication approval.
`catalogue.activations` is the sole public selector, with at most one current
release per catalogue. Supersede the per-entity public selector. Retain previous
activations and scope change counters and reader tokens accordingly.

## How to read the matrix

Join [M2.2](catalogue-matrix.csv) to [M2.1](retirement-matrix.csv) on `kind`
and exact `identity`, including argument types. M2.1 supplies the introduction,
sample callers, earlier rationale and incoming edges at database `668b531`.
Use the [inventory](../database/inventory/README.md) for all recorded links.
`current_status` is the inventory's [usage classification](../database/README.md#evidence-of-use)
based on pinned callers and recorded assessments. `m21` and `proposal` are
design judgements.

| Current objects | KEEP | REWRITE | MERGE | OMIT | REVIEW | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Tables | 82 | 61 | 75 | 10 | 1 | 229 |
| Views | 0 | 16 | 0 | 0 | 0 | 16 |
| Routines | 28 | 495 | 50 | 62 | 0 | 635 |
| **Total** | **110** | **572** | **125** | **72** | **1** | **880** |

KEEP retains the responsibility and current shape subject to dependency checks.
REWRITE adapts the implementation, contract or ownership. MERGE folds logic or storage into
another unit while preserving applicable guarantees. OMIT excludes a structure
from an empty baseline after its gates pass. REVIEW lacks a selected replacement.
`target` gives a proposed table for mapped tables, otherwise a responsible schema
or a dash for omissions. `family` identifies the checks below. A family can
require several operations with different permissions.

For routines, follow all recorded outgoing links to other matrix objects.
A candidate KEEP becomes REWRITE if it depends on a changed target. Repeat
until stable. This conservative rule includes inferred links and indirect
callers, so a later implementation review may find some bodies reusable.
Table classifications concern the proposed shape. Recheck foreign keys,
triggers and privileges separately.

Of 728 earlier KEEP decisions, 109 survive, 517 change to REWRITE and 102 to
MERGE. All **23 unknowns** in the inventory still require [caller investigation](database-redesign.md#unknowns-to-investigate),
including the 22 with proposed destinations. No current object has inventory
status `retirement_candidate`. The 3,311 other inventory entries, including
schemas, roles, constraints, triggers and indexes, need a separate dependency
and privilege review when designing DDL.

### What must survive each cut?

| Family | Required behaviour and evidence before cutover |
| --- | --- |
| Checkpoint | Omit 11 rollback helpers only in the new lane. Preserve the [historical tests and definitions](retirement.md#first-cut-for-a-fresh-database). |
| Workbench | Omit 51 routines and 10 tables for plan packets, groups and proposals. **23 active routines** include the [17 route calls and six coupled calls](retirement.md#routes-and-coupled-calls). Close old routes and overloads, drain jobs, retain receipts, undo, evidence and required history. Verify indirect callers. |
| Assistance | Keep text and worksheet interpretation, settings, quotas, leases and receipts. Fold the text branch of [validate_job_result](../../deploy/032_workbench_coverage.sql) into the worker validator. Test stale leases, budget exhaustion and retry after dispatch. |
| Rules | Trace `community.rules` data and ownership against the app's `recipes.json`. Decide whether persisted recipes need a versioned home before dropping any storage. |
| Intake, Evidence | Replace [library intake](../../deploy/140_library_intake.sql) and duplicate stores. Preserve original locators, selective disclosure, grants, derived lineage, exact version history, undo and recovery. Reject reused keys with changed content. |
| Reconcile, Review | Replace the former submission bridge. Preserve [acceptance safeguards](../contracts/community-acceptance.md), source admission, locked versions, contact choices, actor attribution, selective evidence and atomic site changes. Test late updates, negative decisions and detachment. |
| Reports, Sites | Combine moderation queues with distinct report scopes. Keep private entries, deferrals, reopening and geocoder selection. Test routing, relocation, expired evidence, shared-site impact and stale decisions. |
| Release, Read | Consolidate the [four live Map helpers](retirement.md) into their mapped readers. Freeze dependencies and test interrupted activation, old references, restoration, historical comparison and stale caches. |
| Access, Privacy | Preserve session purpose, revocation, request scope and current contact restrictions, including compound numbers. Test denied cross-catalogue, private and historical reads. |
| Sync, Address | Keep source replay and independent reference build activation. Turn disappearance into review. Test partial deliveries and duplicate runs. |
| Archive, Retention | Consolidate the live [backup guard](../../deploy/133_archive_backups.sql) with its predecessor. Preserve acquisition identity, restore fences, suppression, expiry order and protection of active uses. Test equal bytes with independent retention. |
| Facts, Export | Check typed constraints, site ownership, spatial scope, translation fallback, calendar exceptions and the reserved future export boundary. |

### Dependencies that cross boundaries

- Replace dependencies on `governance.published_heads`, including these six routines.
  `calendar_state` must resolve the calendar pinned by the requested release.
  `save_calendar_links` must validate against the chosen working context.
  `adopt_taxonomy_release`, `create_taxonomy_axis`, `freeze_taxonomy_release`
  and `prioritize_language` must bind to explicit versions and invalidate only
  the appropriate previews or releases. Check `fork_taxonomy_release` for
  implicit publication. Exercise two releases with the same service revision
  and different calendar versions at the same instant.
- Twelve archive routines in the inventory link directly to `editorial`.
  Move `library_actor` and `library_authorize` to `preparation`. Check verified
  identity from `access` and scoped grants, including status and failure
  operations. Rebind archive foreign keys, the grant revocation trigger and
  `export_registry` to the new preparation identities and grant records.
  Restore the registry under the recovery fence. Revalidate current authority
  before reopening access and prove a revoked operator remains denied.
- Replace `address_catalog.civic_key`'s call to `editorial.civic_key` with the
  shared geographic normalizer. Test equivalent keys during address staging
  and site lookup.

## Consumer handoff

The [pinned callers](../database/usage.json) show source dependencies, including
optional paths. Live traffic, deployed flags, private records and external SQL
remain unverified. Breaks require coordinated consumer changes. No compatibility
wrapper or new privilege is assumed.

1. **Database first.** Provide scoped commands for intake, adoption, comparison,
   decisions, reports, release and rollback by republication. Check verified
   sessions, actor capabilities, catalogue and territory in each transaction.
   Keep loaders, workers, moderators, publishers, archive operators and visitors
   separate. Deny direct table access to consumers. Expose bounded evidence
   separately from public output. Qualify objects and harden function search
   paths under [contributor conventions](../contributing.md).
2. **Importer** (`fadb9db4`, `19c8b98f`). Move `sync/db.py` from direct writes
   and per-entity publication to versioned intake and explicitly authorized
   workflows. Replace `withdraw_service` on absence with a discrepancy.
   Adapt `sync/community.py`, `library.py` and `catalogue_provenance.py` to
   adopted versions and exact contributors, including imports without a
   Community submission. Keep `sync/catalogue.py` reference activation separate.
   Rehearse `archive_backup.py` recovery and `archive_flows.py` edition replay.
3. **Community** (app `c5b45af9`). Replace `community/store.py` direct SQL,
   sheet saves, catalogue snapshots and moderation writes with the scoped
   commands. Map local text IDs, receipts and history high-water marks.
   Retire the former `app/backend/api/preparations/` route family after
   transferring shared operations. Replace local session checks and
   `moderation_selection` in the geocoder with verified scoped access.
4. **Map and public directory** (same app). Replace `public.yaml` queries and
   `catalogue_reads.py`, `map_projection_routes.py` and `report_management.py`
   calls. Require catalogue, mode and expected snapshot. Replace [current-head
   contributor filtering](../database/map.md) with release-specific support.
   Keep repeatable reads, stale retry, private derived previews, header, rows,
   facets, detail, same-site filters, prestations, missing points, explicit
   clears and separately authorized evidence and reports.
5. **Operations.** Replace both scheduled purge calls in the [service](../../scripts/retention/egi-retention.service)
   and matching launch configuration. Check repair readers, registry exports
   and restore tooling. Rehearse expiry and rollback with retained dependencies.

### Proposed installation order

Build **from final definitions** on an empty database. Each numbered unit is
one ordinary Sqitch deploy, verify and revert triplet with self-contained SQL,
without `\ir`. Split where native prerequisites or optional providers require it.

1. Extensions, namespaces, roles and default denials
2. Access, actors, audit and policy foundations
3. Source records, assertions and normalization
4. Archive, backup and restore primitives
5. Territory, address builds, vocabulary and language foundations
6. Typed entities, revision graph, sites, schedules and evidence
7. Preparation versions, input links, interpretation and recovery
8. Catalogue composition, reconciliation and moderation
9. Geographic review and site integration
10. Release validation, protection, activation and restoration
11. Public projections and scoped readers
12. Operational entrypoints, retention and final privilege verification

Keep grants and denials with each provider. Defer cross-domain constraints
until both ends exist. Prove ordering in disposable builds before fixing names.
Preserve the released plan and [checkpoint tests](database-redesign.md#compatibility-gates-before-adoption),
including 003, both 082 prefixes, optional geography and the earlier helper
rename fixture. Refresh usage evidence and [inventory checks](retirement.md#checks-required-for-each-proposed-cut).

## Future acceptance scenarios

| Exercise | Expected observation |
| --- | --- |
| Run the [North and South example](catalogue-model.md#what-changes-for-a-moderator) including a third source | One R in North, independent South, every chosen field traceable. Replaying a receipt has no second effect. |
| Reject a false match, retry, then change its evidence | Suppress identical candidates, reopen changed ones, prevent concurrent double assignment. |
| Remove all inputs from R | Keep the prior release available. Require a reviewed decision for independent retention or explicit withdrawal. |
| Two inboxes cover a manual citizen submission. Repeat as staff | One destination and one private Segnalazioni card per submission. An existing-card report creates no second service. |
| Change site hours, translation, calendar and a protected phone after publication | Previously released facts remain stable. New protections apply immediately to both readers, even after restore. |
| Revoke the automation policy and replay an import with a missing record | Block unauthorized advancement. Keep the existing service visible and open a report for the discrepancy. |

These are future native and integrated tests. Compare two clean PostgreSQL/PostGIS
builds, verify permissions and run Sqitch deploy, verify, revert and redeploy,
including populated rollback refusals. Before replacing any database, inventory
retained material, prove backup and recovery, rehearse conversion with abort
criteria and obtain [target-specific authorization](../operations/structural-recovery.md).
Transport storage and consumer implementation are separate assignments.
