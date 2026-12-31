"""Reconcile legacy object decisions, sampled caller lines and handoff ownership."""
import argparse
from collections import Counter
import csv
from functools import lru_cache
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
LEGACY = ROOT / 'legacy/docs'
PLAN = '0c7e111b7f7b96b40da443371ce21566322d1ae8'
APP = 'e402470da253bffb2ab82032a975a0c0a7d1efcd'
IMPORTER = 'fadb9db4fc5b3d6c952e060c30502ea9f824210e'
DEVELOPMENT = '19c8b98fa180e6d5780406c35c89d6b72a22ad68'


@lru_cache(maxsize=None)
def lines(repo, ref, file):
    """Read the exact committed file without changing the caller checkout."""
    return subprocess.check_output(['git', '-C', repo, 'show', ref + ':' + file],
                                   text=True).splitlines()


def reconcile(workspace=None):
    """Recheck the frozen crosswalk and optionally validate consumers at their pins."""
    review = json.loads((LEGACY / 'database/usage.json').read_text())
    catalogue = json.loads((LEGACY / 'database/inventory/inventory.json').read_text())['objects']
    with (LEGACY / 'design/schema-matrix.csv').open() as stream:
        matrix = {r['kind'] + ':' + r['identity']: r for r in csv.DictReader(stream)}
    objects = {k for k in catalogue if k.startswith(('routine:', 'table:', 'view:'))}
    if objects != matrix.keys() or len(objects) != 880:
        raise ValueError('Legacy object coverage changed')
    if any(v['current_status'] != catalogue[k]['status'] for k, v in matrix.items()):
        raise ValueError('Legacy evidence classifications differ')
    unknown = {k for k, v in matrix.items() if v['current_status'] == 'unknown'}
    notes = (ROOT / 'docs/transition/decisions.md').read_text()
    if len(unknown) != 23 or any(k.split(':')[1].split('(')[0] not in notes for k in unknown):
        raise ValueError('Missing follow-up on legacy usage')
    samples = Counter()
    retired = Counter()
    for key, sources in review['calls'].items():
        row = matrix[key]
        if row['proposal'] == 'OMIT':
            retired[row['family']] += 1
        for consumer, methods in sources.items():
            repo, ref = review['sources'][consumer].split()[:2]
            for mode, location in methods.items():
                samples[consumer] += 1
                path, number = location.rsplit(':', 1)
                if row['proposal'] == 'OMIT' and Path(path).name not in (
                        'workbench.py', 'groups.py', 'proposals.py', 'library.py'):
                    raise ValueError(f'Additional retirement caller: {location}')
                if workspace:
                    checkout, revision = {
                        'egi-db': (ROOT, PLAN),
                        'egi-app': (workspace / 'egi_app', APP),
                        'egi-importer': (workspace / 'egi-importer',
                                         IMPORTER if consumer == 'importer' else DEVELOPMENT)
                    }[repo]
                    versions = {ref, revision}
                    if consumer == 'importer':
                        versions.add(DEVELOPMENT)
                    name = row['identity'].split('(')[0].split('.')[1]
                    for version in versions:
                        body = lines(checkout, version, path)
                        if body != lines(checkout, ref, path) or name not in body[int(number)-1]:
                            raise ValueError(f'Caller changed: {key} {consumer} {mode} {location}')
    if sum(samples.values()) != 423 or len(review['calls']) != 344:
        raise ValueError('Caller sample coverage changed')
    if retired != {'Workbench': 23, 'Derivation': 4}:
        raise ValueError('Reopen retirement decisions')
    print('Legacy objects', len(objects), 'usage follow-ups', len(unknown),
          'retired callers', dict(retired), 'samples', dict(samples))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--workspace', type=Path, help='Also recheck sibling sources by revision')
    reconcile(parser.parse_args().workspace)
