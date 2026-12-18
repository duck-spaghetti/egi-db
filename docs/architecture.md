# Database architecture

This overview describes source at database base 34ce935 on 2026-12-18. It is not a
fresh runtime, migration or product acceptance result. Detailed responsibilities
remain in the [contract catalogue](contracts/README.md).

## Information and authority

PostgreSQL/PostGIS is the authoritative persistent store. Canonical identities,
typed revisions, original text, source assertions and explicit editorial selections
remain distinct. Working and published heads identify different states. Review and
publication operate on exact revisions; restoration creates new history instead of
rewriting retained versions. See [canonical operations](contracts/operations.md),
[directory](contracts/directory.md) and [sync](contracts/sync.md).

The database supplies restricted read/write functions to importer and app. The
app owns transport, user journeys, interpretation and worker orchestration; it does
not acquire SQL authority from an arbitrary actor parameter. Moderator sessions,
local library sessions, intake, worker and retention identities have different
contracts. See [access](contracts/access.md), [local sessions](contracts/local-preparation-sessions.md)
and [visitor contributions](contracts/editorial.md).

## Private work and published data

Private Community workspaces preserve original material, item versions, named
read/edit rights and selective editorial snapshots. Acceptance into canonical data
creates a draft, not a publication. Library roots and independent derived work
have separate references, capabilities and ancestry. A parent relationship neither
grants access to a parent nor records publication contribution.

Jobs and workbench plans preserve frozen requests, versions, receipts, budgets and
human acceptance boundaries. The database supplies eligibility/accounting/lifecycle;
provider credentials and dispatch stay with the application worker. See
[preparations](contracts/preparations.md), [acceptance](contracts/community-acceptance.md),
[library](contracts/preparation-library.md), [jobs](contracts/preparation-jobs.md) and
[workbench plans](contracts/workbench-plans.md).

Public directory reads use approved heads and privacy-aware projections. Local
trial/published catalogue readers require their scoped session and coherent
REPEATABLE READ snapshot; a context token is never a grant. Geographical evidence,
factual display state, publication readiness and actual publication are distinct.
Read [catalogue](contracts/catalogue-reads.md), [geography](contracts/geographic-reviews.md)
and [Map projection](contracts/map-projections.md). M2b's remaining publication and
readiness work stays paused.

## Evolution and compatibility

The approved initial design described one delivery place/area per service. It is
preserved in the [initial design archive](archive/initial-database/README.md).
The later approved B115 provider introduces explicit owned service-site bindings:
zero or multiple bindings, no primary site, independent location revisions and
site-specific facts. Existing legacy single-place bodies remain readable; zero-site
and single-site bodies without owned details preserve their compatible body shape.
Owned details and multiple sites use the places array. Read
[owned sites](contracts/preparation-sites.md) for exact identities and boundaries.

This is an approved contract evolution, not a retrospective rewrite of source
identity. Similar offers at distinct places do not automatically become one service;
a shared address or coordinate does not establish identity. The glossary records
the current explicit-cardinality meaning. Original aggregate descriptions are read
with their later extensions, not as a prohibition of multisite input.

Owned private history/recovery, B117 identity normalization and B118 detachment
extend these fences without copying civic verification or publishing. B113/B116
preserve same-site filter semantics; B120 compacts summaries without changing the
complete detail contract; B121 adds thin private Map reads. The current source
includes these changes in dependency order. A retained target's installed plan must
be checked separately; documentation is not execution evidence.

The adopted future source → EGI Standard → EGI Canonical → HSDS direction and newer
taxonomy remain product decisions. Private prototype outputs and HSDS validity do
not silently replace installed SQL or establish publication approval.

## Structure, data and recovery

Sqitch deploy/verify/revert governs schema structure. Data bootstrap and publishing
are separately authorized operations. Released migrations are immutable, with new
changes in dependency order; numeric prefixes alone are not plan order.
Native SQL lifecycle and Sqitch registry lifecycle prove different properties.
Revert may refuse retained data and is not an editorial undo command. See
[development](development.md) and [structural recovery](operations/structural-recovery.md).

## Cross-component references

App owns the project ADR collection and general domain vocabulary. Its accepted
local documentation commit is da2986a in duck-spaghetti/egi-app; it is not an
already-published remote reference. Importer owns acquisition/packages/sync callers
and reference/cartographic builders. This database owns the SQL interfaces they
consume. Exact tool-source revisions are recorded in .checks/tool-source.json;
fixture providers may intentionally select historical revisions for compatibility.
A standalone clone needs declared external fixtures/tools to execute some checks,
but its operating instructions are local. Private workspace evidence stays retained
and classified; no full source corpus or credentials are part of these guides.
