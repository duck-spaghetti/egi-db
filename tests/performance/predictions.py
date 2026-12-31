"""Time the first real prediction batch on two independent, initialized readers."""
from contextlib import ExitStack
import json
import os
from pathlib import Path
from statistics import median
import tempfile
from time import perf_counter_ns

import psycopg

from compare import check_target, local, remote, seed

VERSION = 'e' * 64 + '-6'
QUERY = 'SELECT * FROM api.transport_trip_patterns(%s,%s,%b::text[])'
SAMPLES = 120


def reader(stack, user='fixture_read'):
    """Own the whole connection for a single test client."""
    connection = stack.enter_context(psycopg.connect(user=user, autocommit=True))
    return stack.enter_context(connection.cursor(binary=True))


def resolve(cursors, feed, version, keys):
    """Split one sorted set, send both halves, then return one complete mapping."""
    if len(cursors) != 2 or len(keys) != 500:
        raise ValueError('This comparison requires a pair and one full batch')
    with ExitStack() as batch:
        for index, cursor in enumerate(cursors):
            pipeline = batch.enter_context(cursor.connection.pipeline())
            chunk = keys[index * 250:(index + 1) * 250]
            cursor.execute(QUERY, (feed, version, chunk), prepare=True)
            # Flush both sends before waiting for a response. On backpressure
            # let the driver wait and drain this side safely instead.
            wire = cursor.connection.pgconn
            wire.send_flush_request()
            if wire.flush():
                pipeline.sync()
    # Pipeline exit synchronizes both connections, including errors. No
    # caller can see the first half when the second half fails.
    return {r[0]: r[1:] for cursor in cursors for r in cursor.fetchall()}


def initialize(stack, feed):
    """Probe the exact pair on both sessions, without reading any actual trip."""
    cursors = [reader(stack), reader(stack)]
    for cursor in cursors:
        cursor.execute('SELECT * FROM api.transport_version(%s,%s)', (feed, VERSION))
        if cursor.fetchone() != ('e' * 64, 'egi-transport/6', 1000, 100000, 100000, 800000):
            raise AssertionError('Prediction benchmark requires the matching timetable')
        if remote(cursor, feed, [], False) or remote(cursor, feed, [], True):
            raise AssertionError('Unexpected rows at startup')
    return cursors


def failures(feed, keys):
    """Reject either unauthorized half and a missing edition without partial output."""
    with ExitStack() as stack:
        allowed = initialize(stack, feed)
        wrong = reader(stack, 'fixture_load')
        for pair in ((wrong, allowed[0]), (allowed[1], wrong)):
            try:
                resolve(pair, feed, VERSION, keys)
            except psycopg.errors.InsufficientPrivilege:
                continue
            raise AssertionError('Invalid prediction reader accepted')
        try:
            resolve(allowed, feed, 'a' * 64 + '-6', keys)
        except psycopg.errors.NoDataFound:
            pass
        else:
            raise AssertionError('Unavailable edition returned a result')
        if len(resolve(allowed, feed, VERSION, keys)) != len(keys):
            raise AssertionError('Incomplete retry on the previous exact version')


def measure(path, feed, mode):
    """Alternate engine order and compare every assignment after each timed pair."""
    # The app already builds sorted, distinct trip IDs. The two sets are
    # disjoint. No earlier lookup uses an ID from the measured batches.
    first = sorted(f'T{i * 197 + 41}' for i in range(500))
    following = sorted(f'T{i * 197}' for i in range(500))
    times = {key: [] for key in ('setup', 'first_pg', 'first_sqlite', 'next_pg', 'next_sqlite')}
    for iteration in range(SAMPLES):
        with ExitStack() as stack:
            start = perf_counter_ns()
            cursors = initialize(stack, feed)
            times['setup'].append((perf_counter_ns() - start) / 1e6)
            if mode != 'immediate':
                if len(remote(cursors[0], feed, ['S2'], False)) != 10:
                    raise AssertionError('No scheduled service before realtime')
            if mode == 'late-after-small':
                small = sorted(f'T{i * 197 + 19}' for i in range(32))
                if remote(cursors[0], feed, small, True) != local(path, small, True):
                    raise AssertionError('Smaller forecast mismatch')
            for name, ids in [('first', first), ('next', following)]:
                data = {}
                for engine in (('pg', 'sqlite') if iteration % 2 else ('sqlite', 'pg')):
                    start = perf_counter_ns()
                    value = (resolve(cursors, feed, VERSION, ids) if engine == 'pg'
                             else local(path, ids, True))
                    times[name + '_' + engine].append((perf_counter_ns() - start) / 1e6)
                    data[engine] = value
                if len(value) != 500 or data['pg'] != data['sqlite']:
                    raise AssertionError((feed, mode, name, 'inconsistent predictions'))
    summary = {k: {'median': median(v), 'p95': sorted(v)[113]} for k, v in times.items()}
    print(json.dumps(dict(case='prediction-batch', root=feed, mode=mode, n=SAMPLES, **summary)), flush=True)


if __name__ == '__main__':
    check_target()
    with tempfile.TemporaryDirectory(dir=os.environ['PGHOST']) as tmp:
        for root in ('roma_mobilita', 'trenitalia'):
            target = Path(tmp) / (root + '.sqlite')
            seed(target)
            failures(root, sorted(f'T{i}' for i in range(500)))
            for timing in ('immediate', 'late', 'late-after-small'):
                measure(target, root, timing)
