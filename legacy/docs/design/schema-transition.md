# Transition to the eleven-schema design

**M2.3 · planning only.** [Responsibilities and examples](schema-design.md)
· [New matrix](schema-matrix.csv) · [M2.2 comparison](catalogue-matrix.csv)
· [Installed objects on a fresh build](../database/inventory/README.md)

## What changes?

The existing plan has 14 application schemas and 229 tables. M2.2 proposed
13 schemas and estimated 167 tables with `community.rules` still open. M2.3
has **11 schemas**. The estimate gives **168 candidate tables**,
with different owners and contents. Consolidating namespaces alone removes
no storage. Final signatures, counts, grants and physical design remain open.

| Target | Distinct mapped tables | Additional candidates without a primary input row | Total |
| --- | ---: | --- | ---: |
| `sources` | 16 | — | 16 |
| `preparation` | 24 | — | 24 |
| `cards` | 31 | — | 31 |
| `catalogue` | 29 | `adoptions`, `adoption_members`, `listings`, `shared_entities`, `territories`, `release_entries`, `release_dependencies`, `moderation_withdrawals` | 37 |
| `geo` | 18 | `address_datasets` | 19 |
| `taxonomy` | 10 | `source_mappings` | 11 |
| `i18n` | 8 | — | 8 |
| `ai` | 7 | — | 7 |
| `access` | 12 | `automation_policies`, `visibility_policies` | 14 |
| `api` | 1 | — | 1 |
| `hsds` | 0 | — | 0 |
| **Total** | **156** | **12** | **168** |

Count distinct qualified `target` names on table rows except OMIT, then
add the candidate relations above. The `adoption_members` estimate covers
independent selections within one preparation version, including organizations
and locations without any service listing. `api.export_manifests` remains reserved.
`hsds` uses projections. This estimate gives no performance or capacity result.

- `sources` absorbs `evidence_archive`. A single acquisition record serves
  intake and recovery. Keep independent receipts and content uses, trusted
  storage writers, suppression, backup fences and restoration checks.
- `cards` takes typed facts from `data` and the content revision rules from
  `governance`. `catalogue` takes service identity decisions, verification,
  moderation, release approvals and public selection. Split the two writes in
  [save_offering_facts](../../deploy/042_offering_facts.sql). Keep descriptive
  facts in `cards.offering_facts`. Route `data.offering_matches` decisions
  and reasons to `catalogue.resolution_decisions`. Preserve the difference
  between a tentative match, a merge, an explicit rejection and a deferral.
- `community` and `editorial` give way to a single process. Keep r0.22 as
  the functional reference. `preparation` owns input handling and recovery,
  `ai` owns execution records and `access` owns authorization. Consolidate
  `address_catalog` under `geo` with independent reference activation.
- Replace `audit` as described below. Keep release change tracking and
  administrative event history separate. There is no `directory` or
  `archive` namespace in the target. [M2.4](baseline-plan.md) proposes adding
  `transports` to these eleven schemas.

## Reading the matrix

Join on `kind` and exact `identity` including argument types. `current_status`
comes from the [usage classification](../database/README.md#evidence-of-use).
`m22` and `m22_target` preserve the earlier proposal. The [M2.1 matrix](retirement-matrix.csv)
supplies historical change names and sample callers. **363** rows have a
different action or target from M2.2. The matrix describes the future
baseline. No row constitutes permission to delete an installed object.

| Kind | KEEP | REWRITE | MERGE | OMIT | Total |
| --- | ---: | ---: | ---: | ---: | ---: |
| Tables | 27 | 98 | 89 | 15 | 229 |
| Views | 0 | 16 | 0 | 0 | 16 |
| Routines | 2 | 507 | 59 | 67 | 635 |
| **Total** | **29** | **621** | **148** | **82** | **880** |

KEEP retains the current shape subject to dependency review. REWRITE includes
a change of owner or dependency, even if some implementation can be reused.
MERGE combines responsibilities. OMIT excludes a structure from the clean
baseline after its transition checks. For tables the target is the primary
storage destination. A split can require additional owners, particularly for
events. For routines and views it names the responsible schema. Consumer-facing
operations go through `api` regardless of where internal logic lives.

As in M2.2, follow recorded outgoing links from KEEP routines to matrix objects
until stable. A dependency on a changed target moves the routine to REWRITE.
Inferred links count. Check dynamic callers and all 3,311 supporting inventory
objects separately, including role grants, constraints, indexes and triggers.
All [23 usage unknowns](database-redesign.md#unknowns-to-investigate) still
need investigation. Choosing an owner does not prove a caller is inactive.

### Retirement and reassignment checks

The `family` column groups the following checks. Use M2.2 for historical
analysis. These checks cover the agreed M2.3 boundaries.

| Family | Required checks before replacement |
| --- | --- |
| Checkpoint, Workbench | Preserve the historical lane. Retain the M2.2 gates on 11 rollback helpers and 61 workbench objects including 23 active calls. Drain jobs and retain receipts. |
| Derivation | Omit five tables and five routines for [parent unions and derived identity](../../deploy/102_preparation_derivation.sql). Remove callers in `app/backend/api/community/library.py` at 115, 122, 130 and 142 on app `c5b45af9`. Inventory existing children, parent permissions and frozen origins. Prove historical read and restore before retiring the old lane. |
| Intake, Evidence, Rules | Preserve ordinary [same-item history and recovery](../contracts/preparation-history.md). Replace derived previews with scoped preparation previews. Map `community.rules` and app `recipes.json` to reusable recipes after checking actual contents, defaults and precedence. Reproduce earlier runs using the original recipe version. |
| Adoption, Address, Sites | Migrate territory-based vocabulary and language choices explicitly per catalogue. Verify unscoped catalogues, overlapping territories and independent reference builds. Recheck corrections against every affected binding. |
| Reconcile, Review, Reports | Review changed or removed inputs. Test confirmed and rejected duplicates, a third source, dismissal and deferral. No automatic withdrawal on absence. Keep the geocoder's scoped moderation selection. |
| Archive, Retention, Assistance | Preserve recovery, expiration, scoped access, AI eligibility and budget checks. Rebind the [revocation trigger](../../deploy/133_archive_backups.sql) and registry exports to `access.grants`. Verify revoked access stays denied after restore. |
| Access, Privacy | Check session purpose, source admission, scope, revocation, compound numbers and denied cross-catalogue and historical access. |
| Release, Facts, Export | Check typed constraints and calendar exceptions. Test interrupted activation, frozen dependencies, restore and contact redaction across all projections. Keep export validation separate. |
| DomainEvents, Invalidation, Sync, Read | Replace the event-dependent consumers and separate confirmation and public version checks as below. |

Of the 82 conditional omissions, 27 have active source references. Close the
affected routes and verify retained history before omitting them. The 10
Derivation rows exclude the dedicated union mechanism. Shared history,
geography, reader and recovery operations require rewrites where they still
branch on derived items.

## Replacing audit safely

Current SQL uses these records for several purposes. The changes below are
future consumer obligations, including two distinct importer reads.

| Existing dependency | Replacement contract and test |
| --- | --- |
| [Revision events](../../deploy/003_governance.sql) and [account events](../../deploy/010_access.sql) | Each domain appends attributable actions with time, actor, operation, object, version and reason where applicable. Keep account history in `access`, job history in `ai`, acquisition receipts in `sources` and publication history in `catalogue`. Provide a permission-filtered administrative view through `api`. Test cross-domain chronology without payloads, tokens or private originals. |
| [Supplement eligibility](../../deploy/009_contact_protection_register.sql#L503) and importer `sync/db.py` at `fadb9db4`, `hidden()` lines 220–225 | Read an explicit, catalogue-scoped moderation withdrawal through `api`. Keep the service excluded from supplements and reimport until an authorized later publication supersedes that decision. An unrelated event cannot clear it. |
| Same importer, `state_token()` lines 227–233 | Provide a database-bound confirmation token covering relevant editorial changes, source links and sync versions. Reject stale confirmation even if the public release is unchanged. |
| [Public sequence](../../deploy/004_directory.sql#L746) and [Map](../database/map.md) | Preserve a monotonic public invalidation signal via `catalogue.public_changes` and `api`. Advance it atomically with activation and effective visibility changes, including restrictions without a new release. Preserve global invalidation for unscoped readers. |

For `audit.events`, the matrix names `catalogue.events` for the publication
part only. Keep the other evidence with its owner. Commit domain changes and
attribution together. A failed operation must leave no partial activation,
visible event or counter change. Preserve the current [supplement freshness
rule](../contracts/sync.md) until every dependency is covered. Revalidate
cached public data against effective protections, mode and release. Refuse
cross-scope token reuse and retry stale snapshots in a new transaction.

## Provider and consumer sequence

1. **Database.** Propose contracts for scoped `api` commands, reads, receipts
   and denials. Verify immutable entity versions, release closure and typed
   views. Include negative permission, privacy and concurrency cases. Validate
   `hsds` independently against a chosen version before any distribution.
2. **Importer.** Replace direct SQL and event inspection with the new commands.
   Rehearse replay, changed-body conflicts, partial sync, confirmation, archive
   I/O and restore. Preserve separate reference address activation.
3. **Community and Map.** Replace local SQL and earlier Community routes.
   Keep the [catalogue scenarios](catalogue-model.md), edit grants, receipts,
   same-site filters and scoped evidence. Test private preparation previews,
   release comparisons and stale snapshots end to end.
4. **Operations.** Adapt scheduled purge and repair readers, registry backups
   and revocation handling. Replace every removed identifier in usage evidence
   or reopen the decision. Rebuild and compare two disposable inventories.

For a fresh Sqitch baseline, group final definitions by dependencies. Start
with foundations and access, then sources, shared reference data, typed
entities, preparations and AI, catalogue operations, projections and final
operational checks. Put cross-domain constraints after their providers.
Keep ordinary self-contained deploy/verify/revert triplets without `\ir`.
Schema count does not determine change count. Recheck the earlier 12-unit
estimate against real dependencies and [checkpoint fixtures](database-redesign.md#compatibility-gates-before-adoption).
Run native and Sqitch lifecycle tests, including populated rollback refusals.

Preserve released migrations. Replacing an existing database requires separate
approval, retained-data assessment, backup, rehearsed restore and an abort plan
under [structural recovery](../operations/structural-recovery.md). This
specification changes no installed interface, migration, consumer or grant.
