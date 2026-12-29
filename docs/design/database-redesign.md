# Proposal for a simpler database baseline

See [M2.2](catalogue-transition.md) for the latest proposed owners,
installation units and consumer changes. Earlier alternatives follow.

**M2 proposal.** The [M2.1 retirement assessment](retirement.md) and
[object matrix](retirement-matrix.csv) supersede the original keep-all
recommendation. The selected direction is a fresh baseline with fewer
self-contained Sqitch triplets, preserving r0.22 and retiring the former
Community application in stages. The group boundaries below remain provisional.
See [current architecture](../architecture.md) and
[inventory](../database/inventory/README.md) for what exists today.

## Is anything ready to retire?

The current plan has **0 retirement candidates**, 14 legacy objects,
23 unknowns and one planned object in the inventory. The separate
[conditional proposals](retirement.md) apply to future changes only.
[Usage evidence](../database/usage.json) records pinned source
references, including optional and administrative paths. It cannot establish
production use or disuse.

Apply the same tests to each alternative before changing the plan.

| Option | Responsibility and dependencies | Compatibility cost and retained data | Risk and decision |
| --- | --- | --- | --- |
| Keep | One owner per existing SQL contract | Low caller cost, retain identities and history | Keep where authority or recovery differs |
| Merge | Combine creation steps with the same prerequisites and lifecycle | Medium test cost for empty installs, high conversion cost for stored rows | Group scripts, preserve independent business records |
| Rename | Clarify confusing helpers after tracing all callers and rollback paths | Wrappers, grants and old names needed during transition, stable row keys | Defer until a concrete reader benefit warrants breaking qualified SQL |
| Replace | Build equivalent final definitions on empty targets | High verification cost, preserve old upgrade path and receipts | Prototype only after approval and catalogue comparison |
| Retire | Require no live, indirect, planned or recovery dependency | Prove retention, restore and compatibility for every consumer | Block while obligations or unknown callers remain |

### Current owners and proposed boundaries

The target keeps each qualified interface below with its current owner. The
last column describes the cost and checks **if that boundary changes**.

| Responsibility and apparent overlap | Proposed owner and consumer | Transition, data constraints and tests |
| --- | --- | --- |
| Source versions, selected facts and sync history all describe a service | Keep `sources.record_versions`, `governance.value_evidence` and `governance.record_sync_version` distinct. Importer `sync/db.py` writes evidence and calls `save_revision`. | High. Preserve assertion IDs, source versions, decisions and exact heads. Replay a duplicate and a stale sync, check grants, withdrawal and attribution. |
| Addresses, points and service sites can share coordinates | Keep importer `sync/catalogue.py` on `address_catalog.activate`, territory membership in `geo`, service bindings in `data.service_places` and private reviews in `editorial`. | High. Pin builds and independent site versions. Compare old addresses, failed activation, missing points, inherited facts and multi-site filtering. |
| Standalone and editorial Community both store cards, decisions and reports | Keep `community.preparations`, `releases`, `visible_releases` and `reports` with the trusted local app. Keep `preparation.submit_item` and `editorial.accept_community_item` with the verified editorial path. See [both examples](../database/community.md). | A merge breaks direct SQL, local text keys and private access. Require explicit mapping, consent and receipt policy first. Preserve originals, history pins, assignments and private snapshots. Test visitor redaction and denial of uninvited reads. |
| Standalone bytes, workspace inputs and archive content may share a digest | Keep `community.originals`, `preparation.inputs` and `evidence_archive.acquisitions` under their own authorizations. Library and workspace acquisition calls retain separate identities. | High. [Issue 33](https://github.com/duck-spaghetti/egi-db/issues/33) leaves integration work open. Require scoped acquisition links before any deduplication across workflows. Test restore, expiry and independent uses of identical bytes. |
| Working, approved and publicly visible facts overlap | Keep `governance` heads, `data` payloads, `taxonomy` releases, `i18n` texts and `audit` events. Keep public `api.directory_snapshot` separate from `editorial.catalogue_map_rows` and `catalogue_detail` used by [Map](../database/map.md). | High. Preserve access through `access` and local session functions, version tokens and protected contacts. Test stale snapshots, concurrent writes, published/trial isolation, revocation and report receipts. |

### Renamed routines and compatibility

Keep all 14 legacy entries on the historical plan. For the new baseline,
see [the 11 rollback helpers and the backup exception](retirement.md#first-cut-for-a-fresh-database)
and [the two older overloads](retirement.md#routes-and-coupled-calls).

- [Editorial](../database/inventory/editorial.md) has seven rollback obligations.
  [`editorial.catalogue_detail_before_sites`](../database/inventory/editorial.md#obj-1e3778510fede50e) and `catalogue_safe_geography`
  matter to [revert 113](../../revert/113_catalogue_site_reads.sql).
  The current `catalogue_detail` still calls
  [`editorial.catalogue_detail_before_published_sites`](../database/inventory/editorial.md#obj-37d0228f8a1bf298) in [116](../../deploy/116_published_site_facts.sql),
  with its implementation replaced in [120](../../deploy/120_catalogue_compaction.sql).
  Removing that active helper breaks scoped detail today. The site writer
  `commit_sites_before_owned_identity` serves [revert 104](../../revert/104_preparation_history.sql)
  and [117](../../revert/117_private_site_identity.sql). Keep `geographic_root_start`
  and the list, projection and start routines ending in `_before_reaffirmation`
  for 091 and 092.
- [Preparation](../database/inventory/preparation.md) has three rollback helpers
  (`freeze_workbench_packet_before_context`, `preview_analysis_plan_before_context`,
  `save_items_initial_v1`) and two older `preview_analysis_plan` and
  `amend_analysis_plan` overloads. Preserve the default tasks for older
  workbench clients and test both arities.
- Keep [`address_catalog.begin_snapshot_legacy`](../database/inventory/address_catalog.md#obj-18444e35fbf22c08) for rollback of the catalogue
  build extension and [`evidence_archive.retention_plan_before_backups`](../database/inventory/evidence_archive.md#obj-87943e9dad6186ac) for
  rollback of backup protection. The latter is also required by the current
  retention wrapper in [133](../../deploy/133_archive_backups.sql). Exercise reverse steps with synthetic data,
  including expected refusals. Preserve [`api.export_manifests`](../database/inventory/api.md#obj-b0efd06cfa2ce0a6) for future
  lineage under the [directory contract](../contracts/directory.md#approved-directory-and-future-exports).

### Unknowns to investigate

All 23 remain in place. Count each name within its schema once.

| Schema | Unconfirmed objects | Next evidence to obtain |
| --- | --- | --- |
| `api` | `service_verification` | Inspect downstream reads and export consumers with the reader role. |
| `community` | `rules` | Check deployment and historical recipes against the app's file-based rules. |
| `geo` | `geocoding_cache` | Trace provider adapters and cache expiry jobs. |
| `governance` | `identity_aliases`, `match_candidates`, `subject_bindings` | Trace identity repair, matching scripts and referenced retained IDs. |
| `governance` | `create_calendar`, `fork_taxonomy_release` | Ask calendar and taxonomy maintainers for bootstrap and maintenance calls. |
| `governance` | `prioritize_language`, `register_language`, `propose_translation`, `review_translation`, `publish_translation`, `translation_worklist` | Exercise the translation maintenance workflow and inspect external editor SQL. |
| `editorial` | `catalogue_contributors`, `reopen_ready_handoff` | Check paused publication work and handoff recovery callers. |
| `editorial` | `close_community_item`, `read_intake`, `set_intake`, `revoke_local_sessions`, `set_preparation_grants` | Check moderator and operator tools, including revocation and emergency administration. |
| `evidence_archive` | `retention_plan`, `use_acquisition` | Trace backup, retention and acquisition clients across supported versions. |

Before promoting any object to a candidate, supplement the inventory with
catalogue and source inspection. For example, [004](../../deploy/004_directory.sql)
calls `governance.public_content` from `governance.translation_work` and
[009](../../deploy/009_contact_protection_register.sql) calls
`api.service_contact_visible` from `api.service_contacts`. Verify view options
such as `security_barrier`, dynamic references, inherited grants, rollback
and optional provider branches explicitly.

## How could we reduce the Sqitch plan?

Proposed slices follow the [existing plan](../../sqitch.plan) from top to bottom.
Each row spans consecutive entries, including both endpoints. Keep providers
before their dependents, split at required checkpoints and verify each group
before building the next. The number of groups is provisional.

| Existing changes in plan order | Proposed installation unit |
| --- | --- |
| 001–003 | Foundation, evidence, typed payloads and revision operations |
| 004–009 | Directory, sync and hardened contact visibility |
| 010–013 | Session access, editorial intake and revision bodies |
| 014–022 | Workspace, jobs, submissions, canonical acceptance and proof |
| 023–029 | Source facts, reference resolution and undo |
| 030–037 | Interpretations and workbench execution |
| 038–043 | Editions, worksheets, civic and offering facts, handoff |
| 080–081 | Reference addresses and search |
| `082_community_catalogue` through `085_unknown_delivery_mode` | Community catalogue and delivery compatibility |
| `082_catalogue_builds` through `086_catalogue_canonical_keys` | Address builds, display and lookup |
| 090–095 | Optional geographic review provider |
| 100–102 | Library, local bindings and derivation |
| 110, 111, 112, 114 | Scoped catalogue, contributors and private reports |
| 115, 113, 116, 117, 104, 118 | Owned sites before site readers, identity before history and detachment |
| 119–124 | Report management, summary, Map, evidence and contextual reports |
| 130–133 | Archive storage, retention and backup |
| 134–139 | Acquisition, extraction, workspace recovery and citations |
| 140–141 | Library intake and creator setup |
| 166–167 | Standalone workspace and deferrals |

### Compatibility gates before adoption

1. **Empty installs.** In an isolated prototype, compose final definitions
   per group and retain required initialization, transaction boundaries and
   permission hardening. Resolve deferred references such as geographic site
   checks against later site providers. Compare two fresh PostgreSQL/PostGIS
   catalogues including definitions, options, constraints, ACLs and extension
   metadata. Compare behavior and denial cases from the table above. Run both
   native SQL and Sqitch deploy, verify, revert and redeploy.
2. **Breaking change for tooling.** Replacing change names breaks registry
   references, scripts and fixture selection. Preserve the old plan and test
   lane. Map `003_governance` in [Sqitch checks](../../scripts/sqitch-contracts.sh),
   the first `082_` and the upgrade fixture in [catalogue upgrade](../../tests/test_catalogue_upgrade.py),
   and the omitted 090–095 provider plus 110 verification in
   [native readers](../../tests/test_catalogue_reader_native.py). Add equivalent
   named checkpoints to the new lane before switching CI. Keep absence, failure
   and upgrade tests. Inventory all other name-based callers first.
3. **Populated registries.** Preserve released triplets and registry identities.
   Keep the historical plan available for recovery. Replacing an environment needs a
   separately approved route, inventory of installed states, tested backup
   and restore, rehearsal on an authorized copy, data and privilege comparison
   and an abort procedure under [structural recovery](../operations/structural-recovery.md).
   Never mark a new baseline applied merely because tables exist.

## Where would transports fit?

Propose a separate `transports` domain after source and geographic foundations.
The importer would acquire and normalize data and submit a version through a
restricted write interface. Reference source versions and captures for lineage
and existing geographic identities where the spatial meaning matches. Keep
service-site ownership and canonical publication independent.

Before choosing tables or an interface, inspect the importer's SQLite model,
reader queries, service days crossing midnight, exceptions and edition validity.
Reconcile [issue 31](https://github.com/duck-spaghetti/egi-db/issues/31) and
[issue 32](https://github.com/duck-spaghetti/egi-db/issues/32) on service-day
semantics and edition rollover. Decide how to test equivalence and switch
readers safely. Feed format, retention, grants and SQLite transfer remain open.
This proposal creates no schema and schedules no cutover.
