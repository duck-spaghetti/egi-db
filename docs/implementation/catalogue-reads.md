# Local catalogue readers — M2a

`110_catalogue_reads` supplies internal local reads for `trial` and `published`.
It neither publishes data nor creates source bindings. The M2a branch explicitly
starts from the available M1 providers 100/101/102. Source archives remain in the
library; they are not map contexts. Publication contributor filtering belongs to
M2a-P02; migration111 supplies that extension without changing110.
See [publication contributors](publication-contributors.md).

## Transaction and identity boundary

Start a REPEATABLE READ transaction **before the first query**. Verify the existing
B101 local session with purpose `catalogue`, then call `catalogue_snapshot(mode,
preparation_id)` and the selected reader in that same transaction. Each reader
rechecks library identity and preparation authorization. This is not a public
anonymous API, and a context key never grants access.

Catalogue verification can use the existing global catalogue scope (NULL
preparation/item); scoped reader functions still enforce the requested preparation
ACL. This avoids holding a foreign-key key-share lock from a request-context row
on a preparation while another transaction needs the preparation's mutation lock.
Geographic mutations keep the existing preparation/item binding and RC boundary.
No database transaction may remain open while querying external providers.

The returned snapshot contains schema/row-schema version 1, local access scope,
mode, preparation/context identity, preparation metadata revision, catalogue and
vocabulary revisions, geographic availability and explicit readiness availability.
The catalogue revision combines transactional data/metadata/vocabulary counters,
a fresh migration epoch, and the optional A geographic revision. It is an opaque
equality token. Epoch changes prevent token reuse after revert/redeploy. Counters
are conservative and may invalidate an unaffected context. Read operations do not
increment them; source, work-head, publication, vocabulary, ACL and protection
changes update them in the writer's transaction. Rollbacks preserve them.

A094 optionally supplies `editorial.geographic_catalogue_revision() RETURNS text`.
B calls only this authorized function and the existing item reader, never A's
private journal tables. Both run in the same RR transaction. Missing provider
signatures mean geography is explicitly unavailable; an installed but failing
provider raises its error. Neither condition becomes a missing point. Live
geographic reviews are used only for trial display, never to rewrite published
content retrospectively. Published geography facts captured by M2b remain a
separate provider; this initial reader labels them unavailable.

## Internal functions

All entry points are security definers with fixed `pg_catalog,pg_temp` search path,
revoked from PUBLIC and executable through the existing `egi_writer` role.
Private row, revision and projection helpers have no reader-role grant.

| Function | Inputs after mode/preparation | Result |
| --- | --- | --- |
| `catalogue_snapshot` | — | Current context/snapshot |
| `catalogue_page` | expected snapshot, filters `{}`, offset 0, limit 50, language `it` | Compact rows, counts and page/viewport coverage |
| `catalogue_detail` | entry UUID, expected snapshot, language `it` | Same snapshot, exact scoped summary and allowlisted display fields |
| `catalogue_facets` | expected snapshot, filters `{}`, language `it` | Facet counts on the filtered result |
| `catalogue_taxonomy` | expected snapshot, language `it` | Vocabulary from the same context and revision |

Limits: page 1–200, query text at most 200 characters, structured filters only;
row payload at most 512 KiB per requested block of 50. Filters support query,
category, operational status, has_point, active proposals, and bounded rectangular
viewport. Coverage reports offset/limit/total/returned/next_offset/complete and
bounds; a returned page never claims to be the entire catalogue. Stable ordering
uses name and entry UUID. Details and original evidence are not in the page.

Every secondary reader requires the complete expected snapshot. A superseded
snapshot raises SQLSTATE `40001`, `catalogue_changed`; the app consumer must map
this to structured HTTP 409. Invalid input is `22023`, inaccessible entries remain
not-found, unavailable capabilities are explicit, and no error becomes empty data.
HTTP mappings and cache/URL transitions are not delivered by this DB migration.

Counts distinguish services with/without points, shared markers, proposals and
services with proposals. Readiness is unavailable with NULL ready/blocked counts
until the M2b policy arrives. Trial lists retain every authorized active item,
including those without coordinates, without inventing markers. Proposals come
only from the operator-selected archive/run and latest decisions; historical runs
and parent queues are not automatically active in a derived preparation.

Root trial rows use owned CM items and current working location heads. Derived
rows use their private versions and fixed origins; they do not borrow parent write
authority. Retired private items are excluded. Published reads use actual canonical
published heads and existing privacy-aware public projections, independent of
unpublished CM edits. As minimum D03 containment, a missing-point publication is
read only for a documented telephone/online access channel. This does not claim
to implement M2b's full eligibility predicate or publication snapshot writer.

Trial geography projects only state, valid, latitude/longitude, precision, method,
directions and banner. Actor/review/decision IDs, evidence and notes are excluded
server-side. Detail fields are explicitly allowlisted; raw retained evidence is
available through the separate authorized library path.

## Verification and remaining acceptance

`tests/contract/93-catalogue-reads.sql` checks empty contexts, required RR isolation,
limits and unavailable policy. `tests/test_catalogue_reader_native.py` uses the
existing native psql/OwnedCluster infrastructure and committed synthetic setup in
`catalogue-preview-fixture.sql`; each mutation uses RC, each response uses RR.
It checks scope, revocation, privacy, missing points, proposal counts, shared sites,
private derivations, actual synthetic publications, stale secondary reads,
concurrent commit, rollback, optional-provider errors and epoch reinstallation.
The seam stub is not evidence that the A producer works.

The separate local composition report pins actual A094/B101/B110 and tests
geographic doubt/keep without an item-version change. HTTP 409, scale 1,785/10,000,
client coverage/2D/3D, provenance P02/P03 and whole-set acceptance remain open.
No retained database or ordinary publication is part of these checks.
