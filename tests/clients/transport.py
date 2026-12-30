"""Compare both PostgreSQL projections to independent SQLite joins and race two loaders."""
from contextlib import closing
import json
import sqlite3

from fixture import ROOT, check_target, literal, pair, scalar

DIGEST = {
    'roma_mobilita': '35b8e3b18d2dceace4df77e11a84f0b1c48fcd20a8d292898c21c1af40db08fe',
    'trenitalia': 'fa9467530069aac7f5cf4f4b9c62a04f91912aa132045cc4e047b81605bdd062',
}
LOADER = 'fixture_load'
READER = 'fixture_read'


def export(feed):
    """Use normalized table contents as input and separate joins as the oracle."""
    with closing(sqlite3.connect(':memory:')) as db:
        db.executescript((ROOT / 'tests/fixtures' / (feed + '.sql')).read_text())
        if list(db.execute('PRAGMA foreign_key_check')):
            raise AssertionError('Broken reference fixture')
        patterns = [dict(pattern=i, route_id=r, direction_id=d, headsign=h)
                    for i, r, d, h in db.execute('SELECT * FROM patterns')]
        trips = [dict(trip_id=t, pattern=p) for t, p in db.execute('SELECT * FROM trips')]
        services = dict(db.execute('SELECT * FROM services'))
        departures = [dict(stop_id=s, pattern=p, service_id=services[c], minutes=list(map(int, m.split(','))))
                      for s, p, c, m in db.execute('SELECT * FROM departures')]
        expected = [list(r) for r in db.execute(
            'SELECT stop_id, route_id, direction_id, headsign, service_id, minutes '
            'FROM departures d JOIN patterns p ON d.pattern_id=p.id '
            'JOIN services s ON s.id=d.service ORDER BY 1,2,3,4,5')]
        for row in expected:
            row[-1] = [int(value) for value in row[-1].split(',')]
        mappings = [list(r) for r in db.execute(
            'SELECT trip_id, route_id, direction_id, headsign '
            'FROM trips t JOIN patterns p ON t.pattern_id=p.id ORDER BY trip_id')]
    return {'patterns': patterns, 'trips': trips, 'departures': departures}, expected, mappings


def begin(feed, digest, body):
    """Compute expected export totals independently of chunk order."""
    counts = dict(patterns=len(body['patterns']), trips=len(body['trips']),
                  departure_rows=len(body['departures']),
                  minute_count=sum(len(r['minutes']) for r in body['departures']))
    return (f"SELECT api.transport_begin_load({literal(feed)},'{digest}-6','{digest}',"
            f"'egi-transport/6',{literal(counts)});")


def append(handle, body):
    """Emit the complete fixture payload using the returned UUID."""
    return ''.join(f"SELECT api.transport_append('{handle}','{name}',{literal(rows)});\n"
                   for name, rows in body.items() if rows)


def parity(feed):
    """Read both row sets as the application role and compare every field."""
    digest = DIGEST[feed]
    body, expected, mappings = export(feed)
    ids = list({r['stop_id'] for r in body['departures']} | {'s2'})
    trips = [r['trip_id'] for r in body['trips']]
    args = f"{literal(feed)},'{digest}-6'"
    with pair(LOADER, READER) as (writer, reader):
        handle = writer.query('BEGIN; ' + begin(feed, digest, body))
        writer.query(append(handle, body))
        if writer.query(f"SELECT api.transport_finish('{handle}');") != 'created':
            raise AssertionError('First seal must create the edition')
        if reader.query(f'SELECT count(*) FROM api.transport_version({args});') != '0':
            raise AssertionError('Uncommitted content visible')
        writer.query('COMMIT;')
        groups = reader.query("SELECT jsonb_agg(jsonb_build_array(stop_id,route_id,direction_id,headsign,"
                              "service_id,minutes) ORDER BY stop_id,route_id,direction_id,headsign,service_id) "
                              f"FROM api.transport_departures({args},ARRAY[{','.join(map(literal, ids))}]);")
        actual = reader.query("SELECT jsonb_agg(jsonb_build_array(trip_id,route_id,direction_id,headsign) "
                              f"ORDER BY trip_id) FROM api.transport_trip_patterns({args},"
                              f"ARRAY[{','.join(map(literal, trips))}]);")
        if json.loads(groups) != expected or json.loads(actual) != mappings:
            raise AssertionError((feed, groups, actual, expected, mappings))
    print('SQLite parity', feed, len(expected), 'groups', len(mappings), 'trips')


def races():
    """Stage an interrupted import, then prove serialization and semantic replay."""
    feed = 'roma_mobilita'
    digest = 'd' * 64
    body, _, _ = export(feed)
    start = begin(feed, digest, body)
    missing = f"SELECT * FROM api.transport_trip_patterns('{feed}','{digest}-6',ARRAY['tm']);"
    scalar('BEGIN; ' + start + ' COMMIT;', LOADER, '55000')
    scalar(missing, READER, 'P0002')
    with pair(LOADER, LOADER) as (first, second):
        handle = first.query('BEGIN; ' + start)
        first.query(append(handle, {'patterns': body['patterns']}))
        scalar(f"SELECT api.transport_finish('{handle}');", LOADER, '42501')
        scalar(missing, READER, 'P0002')
        first.query('ROLLBACK;')
        scalar(missing, READER, 'P0002')
        handle = first.query('BEGIN; ' + start)
        second.start('BEGIN; ' + start)
        first.wait_for(second)
        old = scalar(f"SELECT minutes FROM api.transport_departures('{feed}',"
                     f"'{DIGEST[feed]}-6',ARRAY['s1'],ARRAY['metro']);", READER)
        if old != '{1441}':
            raise AssertionError('Older version lost during staging')
        first.query(append(handle, body))
        if first.query(f"SELECT api.transport_finish('{handle}'); COMMIT;") != 'created':
            raise AssertionError('Missing first load')
        other = second.finish()
        second.query(append(other, {part: rows[::-1] for part, rows in body.items()}))
        if second.query(f"SELECT api.transport_finish('{other}'); COMMIT;") != 'replayed':
            raise AssertionError('Concurrent replay produced more than one version')
        if scalar(missing, READER) != 'tm|metro|1|West':
            raise AssertionError('Missing committed trip')
    print('Transport rollback, handle isolation and concurrent replay passed')


if __name__ == '__main__':
    check_target()
    for source in DIGEST:
        parity(source)
    races()
