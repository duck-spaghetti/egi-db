# Scheduled departures for two feeds

**M2.4 proposal · no installed change.** [Baseline](baseline-plan.md) ·
[Consumer revisions](baseline-consumers.md). Proposed Sqitch change
`003_transports` depends on `002_access` in the main EGI database.
The files would be `deploy/003_transports.sql`, `verify/003_transports.sql`
and `revert/003_transports.sql`. The implementation revision is pending.

## Who selects the data?

The importer binds each runtime root to a stable feed key. Proposed values are
`roma_mobilita` and `trenitalia`. These are configuration values for the SQL
adapter. Neither a new manifest field nor a new namespace for GTFS IDs is needed.

| Responsibility | Contract |
| --- | --- |
| Importer | Preserve the exact manifest `version`, `sha256` and `format`. For Rome hash the captured GTFS ZIP. For Trenitalia hash the captured NeTEx `.xml.gz` before conversion. Export departures from the resulting GTFS in both cases. |
| Database | Resolve only the requested `(feed, version)`. Enforce immutable, complete versions. The same version string and the same GTFS IDs can appear independently in both feeds. |
| App | Keep `network.py:load_active`. For each root choose pending when its calendar has service on the requested Rome date, otherwise active. Pin that same version for the network, both service days and trip lookups throughout the request. |
| Files | Retain captures, receipts, status, realtime, route geometry, network and calendar ownership. No SQL active pointer, time-zone conversion, schedule expansion or realtime ingestion. |

The supported starting pair is `egi-transport/6` and the importer's
`<64 lowercase hex sha256>-6`. Reject inconsistent metadata and unsupported
formats. Use the supplied ID as text. SQLite `meta.schema=1` describes the
file layout only. Extending supported formats is an explicit contract change.

## SQL surface

Proposed PostgreSQL signatures below use named parameters. All reads require a
complete exact version, including calls with empty ID arrays, except the metadata
probe. Callers keep the pair in their request context.

```sql
api.transport_version(p_feed text, p_version text)
  RETURNS TABLE(sha256 text, manifest_format text, patterns bigint,
                trips bigint, departure_rows bigint, minute_count bigint)

api.transport_begin_load(p_feed text, p_version text, p_sha256 text,
                         p_format text, p_expected jsonb) RETURNS uuid
api.transport_append(p_load uuid, p_part text, p_rows jsonb) RETURNS bigint
api.transport_finish(p_load uuid) RETURNS text

api.transport_departures(p_feed text, p_version text, p_stop_ids text[],
                         p_route_ids text[] DEFAULT NULL)
  RETURNS TABLE(stop_id text, route_id text, direction_id text, headsign text,
                service_id text, minutes integer[])

api.transport_trip_patterns(p_feed text, p_version text, p_trip_ids text[])
  RETURNS TABLE(trip_id text, route_id text, direction_id text, headsign text)
```

- `transport_version` returns one row or zero if absent. Both data readers
  raise `P0002` on a missing or uncommitted version. A known version with
  unknown IDs, no matching route or only terminal stops returns zero rows.
  A partial load for an existing pair leaves the completed copy readable.
- Treat ID arrays as sets. Null route filter selects all routes. An empty
  array selects none. Reject null required parameters, null elements, empty
  identifiers, invalid feeds and malformed data with `22023`. Preserve case,
  spaces, leading zeros and Unicode exactly. No numeric parsing of IDs.
- Return one group per stop, route, direction, headsign and service, with
  strictly increasing distinct integer minutes. Keep empty direction and
  headsign strings. Return one mapping per known trip independently of
  departures. No promise of result row order.
- Loader and reader are separate NOLOGIN group roles, proposed
  `egi_transport_loader` and `egi_transport_reader`. Each needs database
  CONNECT through its login, USAGE on `api` and EXECUTE on the probe.
  Grant only the three load functions to the loader and the two data reads
  to the reader. Bind each to an authorized machine identity in `access`.
  Deny direct table, sequence and staging access, cross-role execution and
  PUBLIC execution. Use a minimal non-login function owner, qualified objects
  and `search_path = pg_catalog, pg_temp`. Check actual inherited privileges.

## Payload and transaction

Today the importer selects route types 0, 1, 2 and 3, strips the headsign as today,
uses departure time or arrival time, skips missing times, the maximum stop
sequence per trip and `pickup_type=1`, and drops seconds. Its
`gtfs_minutes` already rejects totals outside 0–2879. The proposed loader
must independently check those bounds and accept **all** exported trip
mappings, including trips with zero boardings. Each pattern
number is a positive, batch-local handle for a unique tuple
`(route_id, direction_id, headsign)`. Supply non-null strings. Use integer
minutes from 0 to 2879 inclusive. The producer groups, deduplicates and sorts
before transmission. Reject invalid arrays instead of silently losing data.

`p_expected` must contain exactly four JSON integer counts from 0 to
9223372036854775807 (PostgreSQL bigint). Require `patterns`, `trips`,
`departure_rows` and `minute_count`. `p_part` accepts exactly `patterns`,
`trips` or `departures`. Each nonempty `p_rows` array uses the corresponding
object shown below with exactly the listed fields. Use JSON strings for all
labels and IDs, a positive integer handle up to 2147483647 for `pattern`
and a nonempty integer array for `minutes`. Omit calls for empty sections.

The smallest example below uses one fictional row of each kind. Bind the
UUID returned by begin as `$1` in each subsequent parameterized statement.
The digest is synthetic. The example makes no claim about a real capture.

```sql
BEGIN ISOLATION LEVEL READ COMMITTED;
SELECT api.transport_begin_load(
  'roma_mobilita', repeat('a',64) || '-6', repeat('a',64), 'egi-transport/6',
  '{"patterns":1,"trips":1,"departure_rows":1,"minute_count":1}'::jsonb);
SELECT api.transport_append($1, 'patterns',
  '[{"pattern":1,"route_id":"007","direction_id":"","headsign":""}]'::jsonb);
SELECT api.transport_append($1, 'trips',
  '[{"trip_id":"t1","pattern":1}]'::jsonb);
SELECT api.transport_append($1, 'departures',
  '[{"stop_id":"01","pattern":1,"service_id":"wk","minutes":[1510]}]'::jsonb);
SELECT api.transport_finish($1);
COMMIT;
```

1. Compute expected totals from the complete normalized export before
   sending chunks. `minute_count` sums array lengths. Manifest
   `quality.departures` counts observations before deduplication and
   `quality.trips` can include filtered modes. Neither certifies completeness.
   SQL can check the declared export. Only comparison to an independent
   fixture can catch a producer that declares and sends the same wrong totals.
2. Begin a single transaction per version. Serialize writers for the same
   pair with a transaction advisory lock, then read the current committed
   pair in a fresh READ COMMITTED statement. Bind the load UUID to actor,
   backend and transaction. Append arrays in bounded chunks (proposed maximum
   5,000 rows per call, reduce by byte size in the client). Load referenced
   patterns first. The return is the number accepted in this chunk.
3. Reject unknown fields, type coercion, duplicate keys across rows or
   chunks, referenced patterns outside this load, incorrect counts and invalid minutes.
   Every pattern must have at least one trip, even if a departure already
   references that pattern. An empty departure set with zero `departure_rows`
   and `minute_count` and exported trips is valid. Finish must validate the full set.
   Any failure requires rollback. A deferred constraint trigger on begin
   checks the final state and prevents committing unfinished work.
4. Return `created` after sealing a new version or `replayed` after discarding
   identical staged rows. Compare metadata and both directions of the
   normalized trip and departure sets joined to pattern values. Ignore chunk
   order and local handle renumbering. A different valid body or metadata
   for the same identity raises `23505`. Never replace a completed version.
   Only COMMIT makes success durable. Retry an ambiguous commit by probing
   and replaying the same complete export.

### Storage proposal

Use four private relations. A loading copy and an existing completed copy
can coexist in the same transaction. The load UUID becomes the internal
`version_key`. Readers always resolve that key through a completed version.

| Table in `transports` | Keys and access pattern |
| --- | --- |
| `versions` | PK `version_key`, unique `(feed, version)` for completed rows, capture metadata, expected and actual totals, load ownership and completion time. |
| `patterns` | PK `(version_key, pattern)`. Check uniqueness of the tuple of three strings per version at finish. |
| `trips` | PK `(version_key, trip_id)` and composite FK to a pattern. This supports batched prediction lookup. |
| `departures` | PK `(version_key, stop_id, pattern, service_id)` and composite FK to a pattern. Store one nonempty, one-dimensional `integer[]` per group. Filter routes on joined patterns. |

Use deterministic text equality. Benchmark grouped arrays against one row per
minute on representative synthetic volumes before adding further indexes.
Measure load time, WAL, replay cost, disk size and read latency for typical
and large lists. Compare chunked JSON to COPY into restricted staging only
if measurements warrant a different interface. A single whole-feed JSON
document would couple peak client and backend memory to the largest export.

## Filesystem handoff and recovery

1. **Backfill first.** While both consumers still use format 6, retain SQLite.
   Load and verify active, pending and retained rollback versions per root.
   Stage network and manifest content privately. Keep the existing root lock.
2. **Commit SQL before exposure.** Confirm the exact version and metadata
   after commit, then atomically install its complete directory and switch
   the appropriate manifest. Before promotion of pending, probe again.
   A failed load cannot change either pointer. Rome promotes due pending
   before download, so a later failure in that poll preserves the successful
   promotion. A failure between SQL commit and installation can leave a
   complete unreferenced SQL version that can be reused.
3. **Repair shortcuts.** Rome's `is_current`, `install_version` for an
   existing directory, `promote_pending` and rail's unchanged-capture path
   must all check SQL readiness. Backfill missing rows before claiming
   success. A missing selected version means unavailable for that feed.
   Never fall through to a different SQL version. Disk pruning has no
   authority to remove SQL versions.
4. **Roll back both pointers.** Under the root's poll lock, record the
   desired pair and confirm SQL and network availability for each target.
   Atomically replace active first, then replace pending with the intended
   staged version or remove it. Exclude the withdrawn version from both.
   A due pending still wins until that second step. File updates are
   individually atomic. Readers do not take the writer lock. After any
   interruption resume from the recorded pair and verify the actual
   `load_active` result for today and the next switch date before declaring
   success. Keep version directories available for in-flight readers.
5. **Switch together later.** Removing `departures.sqlite` breaks the
   importer’s documented format 6. Coordinate a format and suffix bump,
   support for both pairs during transition, a regenerated shared fixture
   and updated importer and app readers before removing files. Rehearse
   rollback with the old format still readable. Keep calendar and realtime
   semantics unchanged. No format bump is assigned in this proposal.

## Evidence and proposed tests

Read `transport/departures.py`, `transport/transport.py`, `transport/rail.py`
and `docs/transport/transport-format.md` in the importer, and
`app/backend/api/transport/departures.py` and `tests/test_departures.py` in
the app. Both `tests/fixtures/transport-root` directories contain identical
SQLite bytes (SHA-256 `46ede176471012be78196f6f724f8ddb6f755fa0b663bd7483a4f30571a5cfa5`).
For version `35b8e3b18d2dceace4df77e11a84f0b1c48fcd20a8d292898c21c1af40db08fe-6`
the SQLite joins give the following oracle. All three groups serve `s1`,
headsign `West`, service `svc`. Terminal `s2` has no groups.

| Trip | Route | Direction | Minutes |
| --- | --- | --- | --- |
| tb | bus | 0 | [480] |
| tm | metro | 1 | [1441] |
| tt | tram | 0 | [750] |

The importer's `tests/test_netex.py:document` converted to GTFS also produced
`J1` and `J2` for route `0083_10083`, direction `''`, headsign
`ROMA TUSCOLANA` and minutes `[480,1430]` at stop `1`.

Reference checks on the [inspected revisions](baseline-consumers.md#evidence-boundary)
passed with the importer’s `.venv` (Python 3.12.7, SQLite 3.45.3,
`tests.test_transport.DepartureTests`, `ContractFixtureTests` and
`tests.test_netex.NetexTests`, eight tests) and the app’s
`.local/refactor-venv` (`tests.test_departures`, nine tests). Run via
`python -B -m unittest` from the respective checkout. Another SQLite version
(3.49.1) changed the file header in the byte regeneration test while preserving
the SQL dump. Compare logical query results for PostgreSQL parity.

Two temporary copies of the shared root passed to `next_departures_all`
at 07:50 Rome on 5 January 2026 returned two `s1` bus rows without feed IDs.
With one root missing, aggregate availability remained `available`.
These observations motivate separate per-feed readiness and result keys.

Future database tests on isolated PostgreSQL must compare both result sets
against SQLite, including empty results, then add the following cases.

| Exercise | Required result |
| --- | --- |
| Identical IDs and version across both feeds, different values | Every route filter and trip lookup stays inside its pair. Include leading zeros, blank direction and headsign and a trip with no boardings. |
| Active A, future B, missing C, invalid filter | B is readable before selection. C raises `P0002` even with empty arrays. An empty route array on A returns no rows. |
| Midnight, seconds, duplicate observations, bounds | Preserve 0, 1441, 1510 and 2879. Reject −1 and 2880. On 6 January 2026 at 00:00 in Europe/Rome the previous day's metro is one minute away. `25:10:00` becomes 1510. |
| A departure references a pattern with no trip, totals correct | Finish rejects the load. A trip with no departure remains valid. |
| Two sessions, interrupted load, commit without finish, retry | No staged rows leak. Previous versions remain unchanged. Identical concurrent loads produce one copy. A changed trip or minute with unchanged counts and digest fails. |
| Privileges and lifecycle | Exercise each role, unauthorized calls, handle theft, direct DML and malformed chunks. Verify keys and grants without fixture data. Revert on empty, refuse populated revert and recheck all versions. |

During integration test today's and yesterday's services from the same
network, pending selection before promotion, DST boundaries, local route
filtering, exhausted directions, stale realtime, alerts, partial root
failure, interrupted manifest writes and retries through all shortcuts.
Roll back while pending already serves today's date, interrupt between
pointer writes and resume. Also fail the next download after promotion and
verify the promoted version remains selected.
