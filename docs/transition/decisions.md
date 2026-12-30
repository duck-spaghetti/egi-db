# What happened to the earlier database?

[Home](../README.md) · [Storage](storage.md) · [Consumer scenarios](scenarios.md) · [Recovery](../operations/structural-recovery.md)

The released project `egi_database` ends at `167_community_deferrals`.
Keep it available for old consumers until their coordinated cutover. The
new project builds an empty database. No migration runs against the old
registry, retires existing data or updates a consumer in place.

## Scope of the comparison

At the start of M3, the database evidence at `0c7e111` contained 880 table,
view and routine decisions and 3,311 supporting records. All 423 sampled
caller locations for 344 distinct objects still matched the pinned files.
The comparison covers app `e402470d`, importer `fadb9db4` and development
`19c8b98f`. Compare the four local pins again with
`python3 scripts/transition.py --workspace /path/to/project_egi`.
It checks file contents and object names at the cited lines. This cannot
detect every external query, private workflow or dynamic call.

The historical matrix records 29 KEEP, 621 REWRITE, 148 MERGE and 82 OMIT
decisions. Physical dispositions take precedence over those estimates.
Preserve the 11 historical checkpoint helpers only with that installation.
Defer the unused export manifest until there is an exporter with an approved
policy. The new reader projections remain independent of distribution.

## Confirmed product retirements

A search for qualified names in the pinned app, standalone Community,
importer and database operations found the following production callers
of the 27 active omissions. Keep all legacy tests on the original project.

- 23 workbench calls were confined to the former Community preparation
  routes (`workbench.py`, `groups.py`, `proposals.py`). Retire that product
  surface including packet plans, workbench hypotheses and private groups.
  Preserve versioned runs, evidence, budgeted proposals, receipts, history,
  review and correction in the single preparation process. Do not turn old
  jobs into approved proposals. Drain jobs and retain workbench evidence
  before switching the app.
- Four union and derived-identity calls were in `community/library.py`
  under the backend API. Remove these routes when adapting the app.
  Select members from multiple preparations in one catalogue. Keep original
  workspaces and pins on the old database so retained children stay readable
  until separately assessed. Continue to require separate grants on inputs.

## Disposition of all 23 unconfirmed dependencies

Each capability below has a target even if no live caller could be established.
The scenario identifiers refer to provider acceptance tests. The old names
are diagnostic information for operators, not aliases in the new SQL API.

| Former object | Decision and scope |
| --- | --- |
| `api.service_verification` | Retain attributed verification and release presentation (C4, M1). |
| `community.rules` | Record immutable recipe versions per run (C2). The active r0.22 reader uses `community/sheets/recipes.json`. Check any retained SQL rules for precedence before conversion. |
| `editorial.catalogue_contributors` | Read support from the exact selected release (M1, I3). |
| `editorial.close_community_item`, `editorial.reopen_ready_handoff` | Use explicit case resolution, reopening and deferral (C5). Do not reproduce an obsolete queue. |
| `editorial.read_intake`, `editorial.set_intake` | Retain per-catalogue intake controls (C5). |
| `editorial.revoke_local_sessions`, `editorial.set_preparation_grants` | Revoke verified sessions and resource grants (C1). Both appear in app native authorization tests. |
| `evidence_archive.retention_plan`, `evidence_archive.use_acquisition` | Preserve retention inspection and scoped acquisition use (I5). |
| `geo.geocoding_cache` | Scope reused results to unchanged inputs, method and build (C7). |
| `governance.create_calendar` | Keep exact calendar dependencies and exceptions (M1). Also used by importer native fixtures. |
| `governance.fork_taxonomy_release` | Freeze a distinct new release from copied or edited terms (I4). |
| `governance.prioritize_language` | Apply catalogue-specific language priorities, keeping older releases reproducible (M1). |
| `governance.register_language`, `governance.propose_translation`, `governance.review_translation`, `governance.publish_translation`, `governance.translation_worklist` | Preserve language registration, candidate, review, publication, outstanding work and stale fallback (I4). Importer sync tests exercise the first four. |
| `governance.identity_aliases`, `governance.match_candidates`, `governance.subject_bindings` | Preserve earlier identity links, candidates and unique per-catalogue item assignment (C3). |

Coverage is an implementation obligation. A missing successor blocks the
provider handoff. No historical client gains permission to use a private
table through this mapping.
