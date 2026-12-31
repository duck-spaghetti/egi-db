# Exact timetable editions

[Home](../README.md) · [Storage and ownership](../domains/transports.md) · [SQL index](../database/inventory/inventory-api.md)

The roots are `roma_mobilita` (Roma Mobilità GTFS) and `trenitalia`
(NeTEx converted to GTFS). The edition ID under `egi-transport/6`
is the lowercase SHA-256 digest of the original ZIP or compressed XML
followed by `-6`. All GTFS identifiers remain strings. Compare them only
inside the same root and edition.

## Send one edition

Connect as a registered login inheriting `egi_transport_loader`.
Use one `READ COMMITTED` transaction per edition. Send the exact counts,
then patterns before dependents. Each append accepts 1–5,000 JSON objects.
Omit empty sections. Do not retry a chunk inside a load. Abort and
resend the complete edition if the outcome is uncertain.

```sql
BEGIN;
SELECT api.transport_begin_load('roma_mobilita',repeat('a',64)||'-6',
    repeat('a',64),'egi-transport/6',
    '{"patterns":1,"trips":1,"departure_rows":1,"minute_count":2}') AS handle \gset
SELECT api.transport_append(:'handle','patterns',
    '[{"pattern":1,"route_id":"007","direction_id":"","headsign":""}]');
SELECT api.transport_append(:'handle','trips',
    '[{"pattern":1,"trip_id":"01"}]');
SELECT api.transport_append(:'handle','departures',
    '[{"pattern":1,"stop_id":"001","service_id":"s","minutes":[0,1510]}]');
SELECT api.transport_finish(:'handle');
COMMIT;
```

- `api.transport_begin_load(text,text,text,text,jsonb) → uuid` returns
  a transaction-local handle. Count distinct route, direction and
  headsign triples once. Count all trips and all stop, pattern and
  service groups. Sum the lengths of the minute arrays.
- `api.transport_append(uuid,text,jsonb) → bigint` returns the rows
  accepted in the chunk. A positive integer names a pattern locally.
  Keep empty direction and headsign strings. Each pattern must have
  a trip. A trip with no boarding is still required.
- `api.transport_finish(uuid) → text` returns `created` or `replayed`.
  Input order and local numbering may change. The two resolved row sets,
  digest, format and counts must agree. Competing loads of one edition
  serialize. Changed content raises `23505`. Invalid types, missing rows,
  duplicate pattern meanings or bad minutes raise `22023`. Duplicate
  keys can raise `23505`. A stolen or consumed handle raises `42501`.
  An unfinished transaction cannot commit.

The importer selects modes, takes departure time or arrival time as
fallback, skips terminals and `pickup_type=1`, and converts each boarding
to an integer minute from service-day midnight. Send strictly increasing
distinct integers from 0 to 2879. `25:10:00` becomes 1510. Keep route,
service, stop and trip strings nonempty, including leading zeroes.

## Ask for exactly one edition

Connect as a registered login inheriting `egi_transport_reader`.
The loader may also probe metadata. A public read may be read-only.

```sql
SELECT * FROM api.transport_version('roma_mobilita',repeat('a',64)||'-6');
SELECT * FROM api.transport_departures('roma_mobilita',repeat('a',64)||'-6',
    ARRAY['001'],ARRAY['007']);
SELECT * FROM api.transport_trip_patterns('roma_mobilita',repeat('a',64)||'-6',
    ARRAY['01']);
```

- `api.transport_version(text,text)` returns zero or one row with
  `sha256, manifest_format, patterns, trips, departure_rows, minute_count`.
  Expect counts `1, 1, 1, 2` above. Zero rows indicates an unavailable
  edition. A complete edition can have all four counts equal to zero.
- `api.transport_departures(text,text,text[],text[] DEFAULT NULL)`
  returns `stop_id, route_id, direction_id, headsign, service_id, minutes integer[]`.
  The example yields `001, 007, "", "", s, {0,1510}`. Null routes allow
  all routes. An empty stop or route list selects no groups.
- `api.transport_trip_patterns(text,text,text[])` returns
  `trip_id, route_id, direction_id, headsign`. Expect `01, 007, "", ""`.

Both data functions require a completed edition even for an empty list.
`P0002 transport_version_absent` means missing or uncommitted. A valid
query with no matches yields zero rows. Treat lists as sets. Reject null
elements, empty IDs and null required lists. Group order is unspecified.

## Promote and recover

1. Retain the capture and immutable network files in the exact version
   directory. Verify the calendar, digest, manifest and normalized totals.
2. Finish and **commit SQL before switching either pointer**. If the
   connection is lost during commit, probe counts and replay the entire
   edition before advancing. An earlier pointer remains usable throughout.
3. Stage `pending.json` for a future calendar. Promote to `active.json`
   only when `network.json` allows. Repair an interrupted update by
   checking both pointers and exact SQL editions. Preserve both pre-change
   files, including whether either was absent. Roll back both pointers
   together under the importer lock and keep all referenced editions.
4. App readiness probes each root separately. Carry root and version
   through stops, routes, predictions, outputs and cache keys. Join today
   and yesterday in `Europe/Rome` with their own calendars, including
   after-midnight departures. Realtime, network and capture formats do
   not change.

Example failure path — an active pointer without SQL data needs an exact
backfill from that capture or a pointer rollback. Never choose a different
edition by sorting versions. See [recovery](../operations/structural-recovery.md).

## Lookup cost and client setup

The loader resolves each pattern in its edition before inserting trips
and departures. Both tables retain the three display fields. This spends
space to avoid scanning unrelated direction labels on each stop or
prediction lookup. Unknown patterns fail during append. The source of
these values is always the edition's pattern row. A replay compares the
resolved values, even when the local integers differ.

In 017 the [departures table](../database/inventory/table-transports-departures.md)
also has a B-tree on `(version_key,stop_id)`. It groups repeated stop keys
across patterns and services. The wider primary key still enforces uniqueness.
Both filtered and unfiltered stop batches can use the shorter index.
Reserve time and space for its creation when upgrading a populated copy.
The index adds work to loading and replay. No edition or manifest changes.

Reuse the app's reader connection with prepared statements, bound text
arrays and typed binary results. In Psycopg the measured trip query
uses `SELECT * FROM api.transport_trip_patterns(%s,%s,%b::text[])` to
send the trip array in binary. The stop query uses `%s::text[]`.
At startup, check `transport_version`
and issue the two data calls with empty ID arrays using the same prepared
statements. This prepares generic plans and verifies the selected pair.
Use one reader for stops and small forecasts. For a full 500-trip
batch, reserve two initialized readers together. Split the sorted,
distinct IDs into two sets of 250. Send both queries for the same
immutable feed and version before waiting. Combine the two mappings
only after both calls succeed. On either failure, discard both results
and drain or retire both connections. Bound the total pool and queue a
full batch until a pair is available. Never hold one lease while waiting
for another. No extra SQL privilege or prior forecast is needed.

Keep sessions idle outside requests. Opening a pool costs more than
opening one local file. A missing version makes that root unavailable.
No readiness step selects a different edition.
See [measurement and failure cases](../verification.md#reproduce-the-scale-measurements).
