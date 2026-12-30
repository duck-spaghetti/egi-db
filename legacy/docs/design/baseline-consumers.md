# What has to keep working?

**M2.4 · assessment of the [proposed baseline](baseline-plan.md).**
Functional replacement requires new adapters in the two sibling repositories.
Today's SQL names, local grants and old Community submission routes are
incompatible with the proposed model. The acceptance examples below describe
the database side of the handoff. No new adapter has been exercised.

## Evidence boundary

I compared the samples in [usage.json](../database/usage.json) with app
`e402470da253bffb2ab82032a975a0c0a7d1efcd` (unified app), importer main
`fadb9db4fc5b3d6c952e060c30502ea9f824210e`, its local development ref
`19c8b98fa180e6d5780406c35c89d6b72a22ad68` and database `5932cbe`.
For each consumer and method, the pinned file matched the later inspected
file and the indicated line contained the object's short name. Importer main
samples also matched the development ref. The app inventory pin is `c5b45af9`.

| Evidence group | Objects | Sample references | Conditional omissions with callers |
| --- | ---: | ---: | ---: |
| standalone Community | 14 | 24 | 0 |
| app including prior Community and shared modules | 223 | 226 | 27 |
| Map | 32 | 32 | 0 |
| importer main | 51 | 57 | 0 |
| importer development additions | 70 | 76 | 0 |
| database operations | 8 | 8 | 0 |

There are **344 distinct objects across 423 references**. Groups overlap.
Join each `calls` key to `kind + ':' + identity` in the
[M2.3 matrix](schema-matrix.csv). This checks existing samples only.
It cannot discover every new call, dynamic SQL, deployed configuration,
private data or application-side rules. Transport is additional coverage.

Before implementation close the 23 [unknowns](database-redesign.md#unknowns-to-investigate)
and review the 27 active omissions. Separate 23 workbench dependencies and
four derivation calls from reusable app capabilities. For each caller identify
the replacement operation and test, or a confirmed retirement with no shared
use. Repeat the scan on the revisions actually used for handoff. Keep the
[historical and recovery gates](schema-transition.md#retirement-and-reassignment-checks).

## New Community

The reference is the r0.22 experience in `community/`. Preserve shared services
from `app/backend/api/`. The [current two paths](../database/community.md)
become one canonical workflow. These are provider requirements even where
the existing behavior lives entirely in Python.

| Scenario and caller | SQL behavior to exercise |
| --- | --- |
| C1 · `store.py`, `sheets/repository.py` and `sheets/api.py` | Replace local search-path writes with verified sessions, editor scopes, stable keys, save against expected revision and attributable history. A preparation may be empty, hold originals only, contain partial rows or supply a single organization. Reject stale saves. |
| C2 · `sheets/intake.py`, `recipes.json`, `shared_source.py`, `provenance.py`, `operator_pairs.py` | Freeze recipes, mappings, runs, observations and exact evidence passages. Retain provider, host and per-site associations. Reuse an acquisition across authorized preparations. Revoke one grant without losing the other's evidence. |
| C3 · `sheets/editorial.py` evaluate and snapshot, `repository.py` compose | Move duplicate checks from broad worksheet evaluation to the selected subset and current catalogue. Block unresolved candidates there. Freeze adoption members, including non-service items. Retain negative matches until inputs change. Run the entire [North and South sequence](catalogue-model.md#what-changes-for-a-moderator) including an autonomous correction, third source, detachment and two concurrent moderators. |
| C4 · `sheets/api.py` compare, activate and passages | Retain cumulative added, changed, held and suspended entries, stale comparison rejection and exact history pins. Separate saving a frozen version from public activation. A changed input on an autonomous listing opens a report in each affected catalogue. Publication requires an authorized decision. |
| C5 · `moderation.py` and app report management | One protected Segnalazioni per catalogue. New citizen and staff services enter it privately. Existing-card reports target a revision and optional binding. Test receipt replay, changed-body conflict, every covering inbox, relocation, general fallback, dismissal, reversible deferral and correction history. |
| C6 · `catalogues.py` listing, project and export | Distinguish active with no public version, staff latest and visitor selection. Map stable local identifiers and UUID-derived links through scoped aliases. Hide protected rows and restricted sites. Suppress physical addresses for remote offers. Preserve selectable service/site pairs for CSV. The app retains CSV escaping. |
| C7 · `sheets/budget.py`, `interpret.py`, `positions.py` and `local_geocoder.py` | Persist budgets, leases, retries, model and input versions. Reject revoked dispatch and stale position results. Retain original address, precision, attribution and verification. Re-evaluate changed bindings. Human selection remains separate from a suggestion. |

The local `anncsu-index.sqlite3` street and civic matcher is a second SQLite
dependency. Compare its normalization, precision, coordinate transformation
and no-match behavior with `geo` before any replacement. Community's
`stops.json` proximity and attribution are independent of departure times.
Neither file is retired by [the transport proposal](transports-plan.md).

## Map and shared app readers

Today `app/backend/queries/public.yaml` selects a territory. A territory can
belong to several catalogues in the new design. **Recommend an explicit
catalogue ID in app configuration for the default public map** and explicit
selection in scoped requests. Validate catalogue access and territory
together. Reject missing or ambiguous routing. Preserve unscoped catalogues
without granting global visibility. Never combine overlapping catalogues.

| Scenario and caller | SQL behavior to exercise |
| --- | --- |
| M1 · `public.yaml`, `api.public_sequence`, directory and supplements | Map and Community public reads select the same activated release. Unpublished changes affect preview only. Replace current-head contributor filtering with support pinned to that release. Keep linked supplements fresh and check withdrawals. Preserve translation fallback, calendar exceptions, discovery and hours. |
| M2 · `session.py`, `catalogue_reads.py`, `map_projection_routes.py` | Verify the session purpose in REPEATABLE READ. Bind mode, preparation, catalogue, policy, release and snapshot. Check header, rows, facets, thin summaries and detail against one snapshot. On `40001` restart. Reject token reuse across scopes. |
| M3 · [site reads](../contracts/catalogue-sites.md), address suggestions and `report_management.py` | Keep one service with zero or many bindings. Never satisfy a combined filter from different sites. Preserve explicit clears, prestations, remote delivery, absent points and scoped evidence. Test address matches before and after independent build activation. Authorize reports independently. |
| M4 · [contact protection](../database/map.md#public-directory) and cache checks | Hide a number, address or coordinate after activation. Invalidate affected and global caches even with no new release. Apply restrictions to detail, history, restore, export and HSDS. A failed activation changes neither counters nor visibility. |
| M5 · `api/transport/` and `map_readiness.py` | Probe each selected feed and version. Keep valid empty results distinct from a missing version. Compare scheduled and realtime directions and partial availability per root. |

Two consumer changes are especially important. During migration, existing
Community activation cannot switch Map until the new readers are ready.
At cutover use one release selector. Also, `next_departures_all` assumes
disjoint IDs, `service.py` joins on unqualified stop and route, `nearby.py`
caches by version and the realtime cache uses mtime. Carry feed identity
through selection, joins, responses and cache keys, including requests that
combine roots. Network readability alone cannot establish SQL readiness.

## Importer and operations

| Scenario and caller | SQL behavior to exercise |
| --- | --- |
| I1 · main `sync/db.py` save, plan, confirm and finish | Register captures and preserve source keys, exact links, typed values, refusal details and partial-run outcomes. Accept identical replay once. Refuse changed bodies and stale confirmation after a private edit, link change or sync version advance. |
| I2 · `hidden`, `state_token`, `_withdraw`, `_bring_back` | Replace both event reads using [explicit withdrawal and scoped confirmation](schema-transition.md#replacing-audit-safely). Missing records produce discrepancies. A source reload cannot undo moderation, overwrite a manual correction or restore an ineligible supplement. Rehearse selective recovery. |
| I3 · development `sync/community.py`, `library.py`, `catalogue_provenance.py` | Replace direct per-entity publication with versioned intake, scoped adoption and reviewed release. Preserve authorized automation for clean items, contributor traceability and imports without a Community submission. Never share Segnalazioni. |
| I4 · `sync/catalogue.py`, classifications and translations | Stage and independently activate ANNCSU builds. Preserve grants, normalization and lookup parity. Keep vocabulary loads separate from schema setup. Freeze each adopted axis, mapping and language choice per catalogue. |
| I5 · `archive_flows.py`, `archive_backup.py` and database operations | Preserve intent before I/O, extraction, edition replay, receipts and suppressions. Check registry fences, backup, restored grant revocation and expiry. Adapt purge schedules and repair queries. Test rollback without deleting retained evidence. |
| I6 · `transport/transport.py`, `rail.py` and `departures.py` | Exercise [both timetable versions and loaders](transports-plan.md#evidence-and-proposed-tests), including existing disk directories, unchanged downloads and pending promotion. |

## Evidence still needed for replacement

For every scenario pin a fixture, executable call with named login role,
expected rows or error, state after retry and the consumer revision. Compare
the old behavior on isolated fixtures or document the approved change, e.g.
absence now produces a report. Include denials and concurrency. The database
can ship a tested adapter contract first. Full replacement also requires the
updated importer and app to pass together against that exact database build.
