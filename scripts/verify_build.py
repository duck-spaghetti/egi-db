"""Compare an operator snapshot with a fresh Sqitch installation of an approved commit."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

from probe import OwnedCluster, PG, ROOT, run


def normalize(snapshot):
    """Only installation-local addresses vary. Preserve bodies, ACLs and registry order."""
    rows = {}
    for line in snapshot.splitlines():
        item = json.loads(line)
        item.pop('address', None)
        key = item.get('id') or ('effective:' + item['effective'] if 'effective' in item else
                                 'registry' if 'registry' in item else 'database')
        if key in rows:
            raise ValueError(f'Duplicate snapshot key {key}')
        rows[key] = item
    return rows


def compare(reference, observed):
    """Fail closed and report identities only, never SQL bodies or connection details."""
    differences = sorted(k for k in reference.keys() | observed.keys() if reference.get(k) != observed.get(k))
    if differences:
        raise ValueError(f'{len(differences)} installed differences: {differences[:20]}')
    return hashlib.sha256(json.dumps(reference, sort_keys=True).encode()).hexdigest()


def reference(commit):
    """Use only the selected Git objects for the plan, scripts and deployed modules."""
    git = ['git', '--no-replace-objects', '-C', str(ROOT)]
    if not re.fullmatch('[a-f0-9]{40}', commit) or subprocess.check_output(
            [*git, 'cat-file', '-t', commit], text=True).strip() != 'commit':
        raise ValueError('Full approved commit required')
    with tempfile.TemporaryDirectory() as tmp, OwnedCluster(ROOT, PG, 65432, 'egi_probe') as cluster:
        archive = subprocess.check_output([*git, 'archive', commit, 'sqitch.plan', 'sqitch.conf',
                                           'deploy', 'revert', 'verify', 'sql'])
        subprocess.run(['tar', '-xf', '-', '-C', tmp], input=archive, check=True)
        if run(cluster, "SELECT current_setting('data_directory') WHERE current_database()='egi_probe' "
               "AND inet_server_addr() IS NULL;") != str(cluster.data):
            raise RuntimeError('Test target mismatch')
        for action in ('deploy', 'verify'):
            subprocess.run([os.environ.get('EGI_SQITCH', 'sqitch'), action, '--db-client', PG / 'psql',
                            'db:pg:egi_probe'], cwd=tmp, env=cluster.environment, check=True)
        return normalize(run(cluster, r'\i scripts/build_snapshot.sql'))


def main():
    """Never connect to the target. Its snapshot must be collected separately."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--commit', required=True)
    parser.add_argument('--snapshot', type=Path, required=True)
    args = parser.parse_args()
    expected = reference(args.commit)
    digest = compare(expected, normalize(args.snapshot.read_text()))
    print(args.commit, expected['registry']['registry'][-1], digest)


if __name__ == '__main__':
    main()
