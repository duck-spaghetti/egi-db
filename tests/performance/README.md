# Repeat the local measurements

Run these commands sequentially from the repository root with the
development environment described in `docs/development.md`. Each probe owns
one new socket-only cluster. A failure is fatal. The older case uses the
archived plan and fixtures. The pre-existing app Python environment is
only used for the last comparison. The database and its verification
profiles require no Python driver.

```sh
python3 scripts/probe.py --legacy tests/performance/legacy.sql
python3 scripts/probe.py tests/contract/actors.sql tests/performance/address.sql tests/performance/small.sql
python3 scripts/probe.py tests/contract/actors.sql tests/performance/directory.sql
"$APP_PYTHON" -B scripts/probe.py tests/contract/actors.sql tests/performance/timetable.sql tests/performance/compare.py
```

The last probe uses Psycopg 3.3.8 binary as pinned by the consumer.
The directory probe uses PostgreSQL's bundled `auto_explain` to inspect
the actual page, selective search and detail queries inside the API.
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

Treat peak post-trial allocation and a compacted dataset as different
quantities. Only these private benchmark tables are compacted to measure
the live footprint. Never compact a retained target as a test.
