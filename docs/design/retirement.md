# Retirement assessment for the new baseline

**Historical assessment.** The [M2.2 catalogue design](catalogue-model.md)
and [revised matrix](catalogue-matrix.csv) supersede these proposals.
Use this page for the original caller evidence and rollback obligations.

**M2.1 decision aid · database `5d9b7e4`.** Keep standalone Community r0.22
and retire the previous Community application in stages. Preserve the services
used by Map, import, moderation, retention and recovery. No table qualifies
for removal on the evidence available. No change to a running database is
authorized by this assessment.

[Filter the object matrix](retirement-matrix.csv) · [Current inventory](../database/inventory/README.md)
· [Current workflows](../database/README.md) · [Earlier baseline proposal](database-redesign.md)

| Schema | KEEP | DROP | MERGE | REWRITE | REVIEW | Total |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `community` | 16 | 0 | 0 | 0 | 1 | 17 |
| `preparation` | 138 | 20 | 0 | 7 | 85 | 250 |
| `editorial` | 285 | 7 | 4 | 1 | 11 | 308 |
| `evidence_archive` | 50 | 0 | 0 | 0 | 2 | 52 |
| Other ten schemas | 239 | 1 | 0 | 0 | 13 | 253 |
| **Total** | **728** | **28** | **4** | **8** | **112** | **880** |

**DROP has two distinct conditions.** Filter by the CSV column `reason`.
Only the 11 functions with `reason=Rollback` are candidates for omission
from a clean baseline with unchanged application calls. All 17 with
`reason=Routes` have live code references and must remain until those routes
retire. No physical schema MOVE is recommended.
Renaming a schema would change qualified calls without removing duplicate work.
KEEP means retain the behavior and identity for now. REVIEW also stays installed
until the named question is resolved.

## First cut for a fresh database

Filter `reason=Rollback`. All 11 functions still belong in the old migration
chain. On a fresh database the new revert scripts need only undo their own
changes. Exclude these helpers from the proposed baseline once the matching
verification and recovery tests have replacements.

| Earlier obligation | Functions proposed for omission | Required check |
| --- | --- | --- |
| [Address builds](../../revert/082_catalogue_builds.sql) | `address_catalog.begin_snapshot_legacy` | Keep the supported source-only writer, derived builds and stale activation checks. |
| [Site reads](../../revert/113_catalogue_site_reads.sql) | `editorial.catalogue_detail_before_sites`, `catalogue_safe_geography` | Compare detail redaction, site cardinality and geography with and without a provider. |
| [History](../../revert/104_preparation_history.sql) and [identity](../../revert/117_private_site_identity.sql) | `editorial.commit_sites_before_owned_identity` | Replace the name check in verify 117 and the conditional path in [the native identity test](../../tests/test_private_site_identity_native.py). Assert stable IDs across a recovery cycle explicitly. |
| [Item reviews](../../revert/091_geographic_item_reviews.sql) and [reaffirmation](../../revert/092_geographic_reaffirmation.sql) | `editorial.geographic_root_start`, `geographic_start_before_reaffirmation`, `geographic_list_before_reaffirmation`, `geographic_projection_before_reaffirmation` | Replace verify 092's old privilege check. Exercise current start, reaffirmation, site selection and denial paths. |
| [Workbench context](../../revert/034_workbench_context.sql) | `preparation.freeze_workbench_packet_before_context`, `preview_analysis_plan_before_context` | Replace verify 034's old signature check. Retain tests for frozen inputs and restricted execution. |
| [Source facts](../../revert/023_preparation_source_facts.sql) | `preparation.save_items_initial_v1` | Test literal evidence, item versions, replay and stale writes through the final save interface. |

**Backup exception.** The inventory labels [`evidence_archive.retention_plan_before_backups`](../database/inventory/evidence_archive.md#obj-87943e9dad6186ac)
as legacy because revert 133 restores it. [The installed wrapper](../../deploy/133_archive_backups.sql)
also calls it to compute eligibility before applying backup protection. Keep both
definitions even while the wrapper's external use is unresolved. Test an otherwise
eligible acquisition with protected bytes. A revoked direct grant proves little
about use inside a security definer.

## What retiring the old application entails

### Routes and coupled calls

The retirement unit is the old application surface. The shared database
functions below have their own consumers. In the pinned app,
`community/main.py` runs r0.22 and `community/store.py` selects its schema.
The previous app registers its preparation routes under `configuration.editorial`
in `app/backend/main.py:144–174`. The standalone app uses a different entrypoint,
local text keys, release versions and a separate history. Its
[release and report contract](../contracts/community-workspace.md) supplies no
automatic replacement for these old operator actions.

Filter `reason=Routes`. These 17 `preparation` functions have direct
`egi_editorial` execution rights and current callers. The matrix lists each
signature and the sampled call site under `app/backend/api/preparations/`.

| Consumer | Functions that can leave only after that consumer retires |
| --- | --- |
| `workbench.py` | `start_analysis_plan`, `continue_analysis_plan`, `cancel_analysis_plan`, `retry_uncertain_analysis_packet`, `read_analysis_events`, `read_analysis_record_results` |
| `groups.py` | `get_group_context`, `list_groups`, `save_group`, `list_group_operations`, `apply_group`, `undo_group` |
| `proposals.py` | `read_workbench_proposals`, `read_workbench_proposal_members`, `read_workbench_supports`, `select_workbench_proposals`, `select_workbench_hypotheses` |

Before omission, decide which operator actions r0.22 must retain, retire the
corresponding routes in the app, drain or resolve queued work and preserve
required plans, reasons, receipts and undo history. Recheck clients and
grants. Test an interrupted operation, replay, revocation and concurrent edits.
Keep the historical workbench and group tests on the original plan.

Six more route signatures (`Coupled`) require another pass. Group saves use
`read_group` and group operations read their receipts with `read_group_operation`.
Plan writers use `read_analysis_plan` and `read_analysis_coverage`. The longer
`preview_analysis_plan` and `amend_analysis_plan` signatures also support two
older overloads (`Overloads`). The [wrappers](../../deploy/037_workbench_workflow.sql)
supply two default tasks. The pinned app passes explicit tasks in
`workbench.py:57,124`. Verify old
clients and tests before withdrawing either arity.

### Shared work to preserve or rewrite

| Matrix reason | Overlap and proposed owner | What would break and how to verify |
| --- | --- | --- |
| Standalone | Keep `community` responsible for local preparations, history, release pins, inbox routing, decisions and ledger. | Exercise latest staff versus active visitor versions, private field filtering, relocation and reversible deferral. No cross-schema application edge establishes canonical publication. |
| Bridge | Redesign [`editorial.library_intake`](../database/inventory/editorial.md#obj-9e20bcbeeed7697b) as the old UI retires. Preserve the scoped library contract until its replacement is tested. | [140](../../deploy/140_library_intake.sql) calls `put_input`, `create_items`, `save_items` and `submit_item` for manual entry, reads snapshots for the queue and invokes native worksheets for uploads. Test each action, workspace isolation and retries. |
| Workspace, Moderation | Keep private versions, evidence, submission and explicit draft acceptance separate from local releases. | [111](../../deploy/111_publication_contributors.sql) references `community_resolutions` and checks snapshots. Map filters by contributor. Importer development calls the recording function with a null contribution in `sync/catalogue_provenance.py:127`. Test both null and accepted contributions, stale heads and admission. |
| Library, Geography, Readers | Keep `editorial` sessions, library identities, catalogue versions, site history, scoped Map and private reports. | `catalogue_versions` anchors nine referencing tables. Map and importer development both use `preparation_descriptor`. Test trial versus published, derived versions, missing points, contact protection and report receipts. See [Map](../database/map.md). |
| Archive | Keep acquisition, extraction, backup and workspace links. Standalone originals remain a distinct source of bytes. | Importer development `sync/archive_backup.py:118–149` reads and restores workspace state. `sync/archive_flows.py:166` registers archived editions. Test scope, recovery and independent retention of equal bytes. A digest cannot identify the acquisition. |
| Core, Export | Keep canonical data, sync, public API, access, geography, references and the reserved export manifest. | Recheck actor scope, grants, publication, importer replay, privacy and address activation. See [service lifecycle](../database/service-lifecycle.md) and [export contract](../contracts/directory.md#approved-directory-and-future-exports). |

**Workers.** Seven routines combine old features with surviving operations.
Separate workbench packet handling from text jobs in `claim_job_before_archive`,
`start_dispatch` and `finish_job`. Preserve lease, budget and eligibility checks.
Replace the workbench summary in `read_workspace` only after its readers move.
The [scheduled purge](../../scripts/retention/egi-retention.service) reaches
`purge_job_payloads`, `purge_job_payloads_before_groups` and
`purge_job_payloads_before_coverage` through the trash wrappers. Consolidate
their cleanup only after preserving the [expiry checks](../../deploy/033_private_groups.sql)
and deletion order. Test expired and still-active data, including job receipts.

**Map.** Each of the four MERGE helpers has one identified caller. The CSV
`target` names the function that should absorb its logic. Preserve the visible
signature, current owner, grants and security mode. Start from the final
[116 wrappers](../../deploy/116_published_site_facts.sql) and
[120 detail implementation](../../deploy/120_catalogue_compaction.sql).
Compare empty, single and multiple sites, same-site filters, inherited versus
cleared fields, stale snapshots and redaction. These helpers run today.

## Decisions still needed

| REVIEW reason | Count | Evidence needed before deciding |
| --- | ---: | --- |
| Workbench | 37 | Which frozen plans, groups, proposals and receipts must remain accessible after operator routes close? Trace the worker and retention chain before retiring storage. |
| Jobs | 23 | Which interpretation features survive? Prove parity for leased jobs, privacy, settings and budget reservations. The standalone ledger alone cannot supply those guarantees. |
| Handoff | 21 | Check readiness and moderation with the geocoder owner. `app/backend/api/geocoder/router.py` uses `moderation_selection`. Preserve pending cases and decisions. |
| Coupled and Overloads | 8 | Resolve the six shared readers/writers and two compatibility signatures described above. |
| Unknown | 23 | Follow the [object-specific investigations](database-redesign.md#unknowns-to-investigate). For example, r0.22 reads `recipes.json` in `community/sheets/intake.py:9`. That leaves historical use of `community.rules` open. |

## Evidence and limits

The [CSV](retirement-matrix.csv) covers all 229 tables, 16 views and 635
routine signatures once. The other 3,311 inventory entries remain unchanged,
including every constraint, trigger, index, sequence, role, extension and
schema. Review those dependencies again with any future structural proposal.
`first_change` identifies introduction. Follow later definitions and renames
in the [index](../database/inventory/objects.md). `incoming_edges` counts
all incoming inventory links, including inferred and ambiguous ones.
`sample_callers` uses [pinned source references](../database/usage.json).
Blank cells do not establish disuse.

Rebuilt the plan on isolated PostgreSQL 18/PostGIS. For the 28 conditional
omissions checked incoming links, `pg_depend`, effective EGI role execution
rights and other application routine bodies. All 28 had zero incoming graph
edges and zero recorded dependants. The 11 rollback helpers had no EGI role
execution rights and no other routine-body name matches. Three names from
Routes also appear as receipt keys in [033](../../deploy/033_private_groups.sql)
and [036](../../deploy/036_workbench_supports.sql). Those strings are part
of replay semantics. Checked the pinned app and both importer revisions for
references. Dynamic SQL, external clients, deployed flags, retained records
and production traffic remain unverified.

## Checks required for each proposed cut

1. Preserve the historical test lane. The [inventory test](../../tests/test_inventory.py)
   checks that `catalogue_detail_before_published_sites` used to be
   `catalogue_detail`. On the new baseline replace that historical assumption
   with a disposable rename fixture and assert equivalent final detail behavior.
   If retiring `apply_group`, replace [verify 033](../../verify/033_private_groups.sql)
   with checks for the surviving grants and denied direct access.
2. Update [usage evidence](../database/usage.json) for each affected identity
   and for surviving objects whose reasons point at it. If all 28 omissions
   and four merges proceed, 17 direct entries and 15 decisions would lose
   their targets. Another 25 decisions cite those routines as sources.
   For instance, three helpers cite the old detail implementation. Trace
   replacement edges or reopen the decisions. Refresh the [worked example](../database/README.md#updating-evidence)
   and the matrix at the new revision. Never silence the orphan check.
3. [Regenerate and check](../development.md#inventory) on two fresh builds.
   Compare object, grant, behavior and privacy differences against the approved
   changes. Run the native and Sqitch lifecycle tests, including populated
   rollback refusals, then test affected consumers before any switch.

## Baseline boundary

Recreate from final definitions on empty targets. Keep the existing Sqitch
`deploy/`, `verify/` and `revert/` triplets, combining related definitions
inside self-contained changes without `\ir`. Revisit the earlier grouping
after the decisions above. Preserve the historical plan and checkpoint tests.
Before any environment replacement, identify retained records, prove backup
and recovery and obtain target-specific authorization under
[structural recovery](../operations/structural-recovery.md). Transport work
remains separate.
