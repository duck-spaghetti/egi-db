"""Deploy the plan and inspect an owned PostgreSQL database before fixtures."""
import json
import os
from pathlib import Path
import re
import subprocess
import sys

from devtools_source import source

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).parent


def plan():
    """Preserve Sqitch order, reject unsupported entries instead of skipping them."""
    names = []
    for line in (ROOT / 'sqitch.plan').read_text().splitlines():
        if line.strip() and not line.lstrip().startswith(('%', '#')):
            name = line.split()[0]
            if not re.fullmatch(r'[0-9]{3}_\w+', name) or name in names:
                raise ValueError(f'Unsupported or duplicate plan entry: {name}')
            names.append(name)
    if not names:
        raise ValueError('Empty plan')
    return names


def query(cluster, sql):
    """Run only on this cluster's private socket with the pinned client."""
    result = subprocess.run(
        [cluster.binary / 'psql', '-XqAt', '-v', 'ON_ERROR_STOP=1', '-f', '-'],
        env=cluster.environment, cwd=ROOT, text=True, input=sql,
        capture_output=True, timeout=180)
    if result.returncode:
        raise RuntimeError(result.stderr[-2000:])
    return result.stdout.splitlines()


def deploy(cluster):
    """Observe object addresses after each deploy, discarding addresses at export."""
    expected = f'egi_inventory|{cluster.data}|socket'
    if query(cluster, """SELECT current_database(), current_setting('data_directory'),
                          coalesce(inet_server_addr()::text, 'socket');""") != [expected]:
        raise RuntimeError('Inventory target identity mismatch')

    names = plan()
    trace = (HERE / 'history.sql').read_text()
    steps = [r'\set QUIET on']
    for name in names:
        steps.extend([r'\o /dev/null', rf'\i deploy/{name}.sql', r'\o',
                      rf'\set change {name}', trace])
    history = {}
    for line in query(cluster, '\n'.join(steps)):
        address, xid, label, name = json.loads(line)
        changes = history.setdefault(address, [])
        if not changes or changes[-1][0] != xid:
            changes.append((xid, name, label))
    query(cluster, '\\o /dev/null\n' + '\n'.join(rf'\i verify/{name}.sql' for name in names))
    return history


def inspect_cluster(cluster):
    """Read only structural metadata and a separate control query."""
    history = deploy(cluster)
    return read_catalogue(cluster, history)


def read_catalogue(cluster, history):
    """Reconcile the current database with independent identity projections."""
    rows = [json.loads(row) for row in query(cluster, (HERE / 'catalog.sql').read_text())]
    boundaries = rows.pop()
    for row in rows:
        address = row.pop('address')
        row['changes'] = [{'change': name, 'name': label}
                          for _, name, label in history[address]]
    controls = query(cluster, (HERE / 'controls.sql').read_text())
    identities = [row['id'] for row in rows]
    if sorted(identities) != sorted(controls):
        raise ValueError(f'Catalogue reconciliation failed: {sorted(set(identities) ^ set(controls))[:10]}')
    if len(set(identities)) != len(identities):
        raise ValueError('Duplicate inventory identity')
    return rows, boundaries


def extract():
    """Use the same resource owner as the native lifecycle, never an ambient DSN."""
    try:
        source(ROOT)
    except (OSError, ValueError, KeyError, subprocess.SubprocessError) as error:
        print('Inventory blocked: pinned developer tools unavailable', file=sys.stderr)
        raise SystemExit(2) from error
    from devchecks.resources import OwnedCluster, PrerequisiteError

    binary = Path(os.environ.get('EGI_PG_BIN', '/Library/PostgreSQL/18/bin'))
    try:
        for tool in ('postgres', 'psql', 'initdb', 'pg_ctl', 'createdb'):
            if not os.access(binary / tool, os.X_OK):
                raise PrerequisiteError(f'Missing PostgreSQL program: {tool}')
        version = subprocess.check_output([binary / 'postgres', '--version'], text=True).strip()
        if not version.startswith('postgres (PostgreSQL) 18.'):
            raise PrerequisiteError('PostgreSQL 18 required')
        with OwnedCluster(ROOT, binary, 65432, 'egi_inventory') as cluster:
            missing = query(cluster, """SELECT required FROM (VALUES ('postgis'), ('pg_trgm')) ext(required)
                WHERE NOT EXISTS (SELECT FROM pg_available_extensions WHERE name=required);""")
            if missing:
                raise PrerequisiteError(f'Missing extensions: {missing}')
            rows = inspect_cluster(cluster)
            print(version, query(cluster, "SELECT public.postgis_lib_version();")[0], file=sys.stderr)
            return rows
    except PrerequisiteError as error:
        print(f'Inventory blocked: {error}', file=sys.stderr)
        raise SystemExit(2) from error
