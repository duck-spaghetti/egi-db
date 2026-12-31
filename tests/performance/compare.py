"""Compare exact timetable rows at the Python call boundary on an owned socket."""
from contextlib import closing
import json
import os
from pathlib import Path
import sqlite3
from statistics import median
import sys
import tempfile
from time import perf_counter_ns

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'clients'))
from fixture import ROOT, check_target
import psycopg


def seed(path):
    """Use the fixture's real DDL and exactly the same synthetic population as PostgreSQL."""
    source = (ROOT / 'tests/fixtures/roma_mobilita.sql').read_text()
    with closing(sqlite3.connect(path)) as db:
        db.executescript('\n'.join(line for line in source.splitlines() if not line.startswith('INSERT')))
        db.execute("INSERT INTO services VALUES(1,'weekday')")
        db.executemany('INSERT INTO patterns VALUES(?,?,?,?)',
                       ((i, f'R{i}', str(i % 2), f'Terminus {i}') for i in range(1, 1001)))
        db.executemany('INSERT INTO trips VALUES(?,?)', ((f'T{i}', i % 1000 + 1) for i in range(100000)))
        db.executemany("INSERT INTO departures VALUES(?,?,1,'355,410,470,580,640,950,1441,1510')",
                       ((f'S{i // 10}', i % 1000 + 1) for i in range(100000)))
        db.commit()
    print('sqlite', sqlite3.sqlite_version, 'bytes', path.stat().st_size)


def local(path, keys, trips):
    """Read the immutable file using the application's one-connection-per-call convention."""
    sql = ('SELECT t.trip_id,p.route_id,p.direction_id,p.headsign FROM trips t '
           'JOIN patterns p ON p.id=t.pattern_id WHERE t.trip_id' if trips else
           'SELECT d.stop_id,p.route_id,p.direction_id,p.headsign,s.service_id,d.minutes FROM departures d '
           'JOIN patterns p ON p.id=d.pattern_id JOIN services s ON s.id=d.service WHERE d.stop_id')
    with closing(sqlite3.connect(f'file:{path}?mode=ro&immutable=1', uri=True)) as db:
        rows = db.execute(sql + ' IN (' + ','.join('?' * len(keys)) + ')', keys)
        if trips:
            return {r[0]: r[1:] for r in rows}
        return [r[:5] + ([int(x) for x in r[5].split(',')],) for r in rows]


def remote(cursor, root, keys, trips):
    """Use a pooled connection and the pinned app driver's typed binary rows."""
    statement = ('SELECT * FROM api.transport_trip_patterns(%s,%s,%b::text[])' if trips else
                 'SELECT * FROM api.transport_departures(%s,%s,%s::text[])')
    rows = cursor.execute(statement, (root, 'e' * 64 + '-6', keys), prepare=True).fetchall()
    return {r[0]: r[1:] for r in rows} if trips else rows


def ready(path, root):
    """Time the first typed request on a fresh connection after readiness checks."""
    connecting = perf_counter_ns()
    with psycopg.connect(user='fixture_read', autocommit=True) as pool, pool.cursor(binary=True) as db:
        started = perf_counter_ns()
        connection_ms = (started - connecting) / 1e6
        db.execute('SELECT * FROM api.transport_version(%s,%s)', (root, 'e' * 64 + '-6'))
        if db.fetchone()[2:] != (1000, 100000, 100000, 800000):
            raise AssertionError('Unexpected edition totals')
        if remote(db, root, [], False) or remote(db, root, [], True):
            raise AssertionError('Empty ID list must return no matches')
        # Prime a representative, disjoint current realtime batch. Never rely
        # on a particular naming convention or the same keys as the timed call.
        previous = [f'T{i * 197 + 41}' for i in range(500)]
        if len(remote(db, root, previous, True)) != len(previous):
            raise AssertionError('Startup trip coverage')
        print(json.dumps(dict(case='startup', root=root, connection_ms=connection_ms, ms=(perf_counter_ns() - started) / 1e6)))
        for size in (1, 40, 500):
            trips = size == 500
            keys = [f'T{i * 197}' if trips else f'S{i * 233}' for i in range(size)]
            start = perf_counter_ns()
            old = local(path, keys, trips)
            middle = perf_counter_ns()
            new = remote(db, root, keys, trips)
            end = perf_counter_ns()
            if (old != new if trips else sorted(old) != sorted(new)):
                raise AssertionError('Ready connection mismatch')
            print(json.dumps(dict(case='ready', root=root, size=size, sqlite_ms=(middle - start) / 1e6,
                                  postgresql_ms=(end - middle) / 1e6)))


def compare(path, root):
    """Measure equivalent results before comparing them outside the timed interval."""
    with psycopg.connect(user='fixture_read', autocommit=True) as pool, pool.cursor(binary=True) as db:
        for size in (1, 40, 500):
            trips = size == 500
            keys = [f'T{i * 197}' if trips else f'S{i * 233}' for i in range(size)]
            timings = {'sqlite': [], 'postgresql': []}
            # Separate the first call and nine plan/cache warm-ups from 120 hot reads.
            for _ in range(130):
                start = perf_counter_ns()
                old = local(path, keys, trips)
                mid = perf_counter_ns()
                new = remote(db, root, keys, trips)
                end = perf_counter_ns()
                if len(new) != (size if trips else size * 10) or (old != new if trips else sorted(old) != sorted(new)):
                    raise AssertionError((size, 'inconsistent timetables'))
                timings['sqlite'].append((mid - start) / 1e6)
                timings['postgresql'].append((end - mid) / 1e6)
            for engine, samples in timings.items():
                print(json.dumps(dict(case='resolved', root=root, size=size, engine=engine, n=120,
                                      first_ms=samples[0], median_ms=median(samples[10:]),
                                      p95_ms=sorted(samples[10:])[113])))


if __name__ == '__main__':
    check_target()
    print('psycopg', psycopg.__version__, psycopg.pq.__impl__)
    with tempfile.TemporaryDirectory(dir=os.environ['PGHOST']) as tmp:
        for feed in ('roma_mobilita', 'trenitalia'):
            target = Path(tmp) / (feed + '.sqlite')
            seed(target)
            compare(target, feed)
            for _ in range(30):
                ready(target, feed)
