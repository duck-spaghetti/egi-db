# Repeat the local measurements

Follow the [measurement commands](../../docs/verification.md#reproduce-the-scale-measurements)
in order with the [development environment](../../docs/development.md).
Each probe owns one new socket-only cluster. A failure is fatal.
The older cases use the archived plan and fixtures. Only the timetable
comparison uses the pre-existing app Python environment with Psycopg.
The database and its verification profiles require no Python driver.
The Map, address and timetable probes validate actual nested plans through
PostgreSQL's bundled `auto_explain` module after timing.

The wrappers measure reads in a backend after the first invocation and
nine warm-ups. Each SQL trial supplies the same synthetic population.
Bulk samples include validation through the last function call. Payload
construction and the outer commit or rollback are outside the timer.
Use the median across all three samples.

The timetable comparison also checks every returned field after each
measurement. The SQLite file uses the original fixture schema and is
reopened read-only for each call. The SQL reader uses a persistent typed
binary cursor. The first call, hot reads and startup are separate samples.
Cold means the first invocation on a backend for that case. No system
cache is flushed. `ready` times the first full lookup after a real
metadata probe, empty-list checks and a disjoint 500-trip startup batch.
Startup is measured on 30 additional fresh connections per feed. The trip
array uses Psycopg binary parameters. Stop parameters use automatic selection.
Time connection setup separately from queries.

Use `compare.py` as a single-reader control. Use `predictions.py` for the
first full forecast with two readers. The latter does no full-sized warm-up
on the pair, alternates engine order and includes joining both halves in the
time. Report the first and next batch for all three arrival scenarios and
both feeds. See the [reader contract](../../docs/contracts/transports.md#lookup-cost-and-client-setup).

Treat peak post-trial allocation and a compacted dataset as different
quantities. Only these private benchmark tables are compacted to measure
the live footprint. Never compact a retained target as a test.
